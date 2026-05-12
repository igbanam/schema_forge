# frozen_string_literal: true

require "test_helper"

class ParserTest < Minitest::Test
  def parse(xsd)
    SchemaForge::Parser.parse(xsd, base_path: ".")
  end

  def test_empty_schema_returns_document
    doc = parse(<<~XSD)
      <schema xmlns="http://www.w3.org/2001/XMLSchema"
              targetNamespace="http://example.org/"/>
    XSD

    assert_kind_of SchemaForge::Schema::Document, doc
    assert_equal "http://example.org/", doc.target_namespace
    assert_equal [], doc.types
    assert_equal [], doc.elements
  end

  def test_namespaces_captured
    doc = parse(<<~XSD)
      <schema xmlns="http://www.w3.org/2001/XMLSchema"
              xmlns:here="http://example.org/"
              targetNamespace="http://example.org/"/>
    XSD

    assert_equal "http://example.org/", doc.namespaces["here"]
  end

  def test_no_target_namespace
    doc = parse(<<~XSD)
      <schema xmlns="http://www.w3.org/2001/XMLSchema"/>
    XSD

    assert_nil doc.target_namespace
  end

  def test_malformed_xml_raises_parse_error
    assert_raises(SchemaForge::ParseError) { parse("<schema") }
  end

  def test_simple_type_with_length_restriction
    doc = parse(<<~XSD)
      <schema xmlns="http://www.w3.org/2001/XMLSchema">
        <simpleType name="MyType1">
          <restriction base="base64Binary">
            <length value="10"/>
          </restriction>
        </simpleType>
      </schema>
    XSD

    st = doc.types.first
    assert_kind_of SchemaForge::Schema::SimpleType, st
    assert_equal "MyType1", st.name
    refute st.anonymous
    assert_kind_of SchemaForge::Schema::Restriction, st.body
    assert_equal "base64Binary", st.body.base.local_name
    assert_equal SchemaForge::Parser::XSD_NS, st.body.base.namespace
    assert_equal 10, st.body.facets[:length]
  end

  def test_simple_type_with_enumeration
    doc = parse(<<~XSD)
      <schema xmlns="http://www.w3.org/2001/XMLSchema">
        <simpleType name="Status">
          <restriction base="string">
            <enumeration value="active"/>
            <enumeration value="inactive"/>
          </restriction>
        </simpleType>
      </schema>
    XSD

    st = doc.types.first
    assert_equal %w[active inactive], st.body.facets[:enumeration]
  end

  def test_simple_type_with_pattern
    doc = parse(<<~XSD)
      <schema xmlns="http://www.w3.org/2001/XMLSchema">
        <simpleType name="Code">
          <restriction base="string">
            <pattern value="[A-Z]{3}"/>
          </restriction>
        </simpleType>
      </schema>
    XSD

    assert_equal "[A-Z]{3}", doc.types.first.body.facets[:pattern]
  end

  def test_simple_type_with_numeric_facets
    doc = parse(<<~XSD)
      <schema xmlns="http://www.w3.org/2001/XMLSchema">
        <simpleType name="N">
          <restriction base="int">
            <minInclusive value="1"/>
            <maxInclusive value="100"/>
            <totalDigits value="3"/>
          </restriction>
        </simpleType>
      </schema>
    XSD

    f = doc.types.first.body.facets
    assert_equal 1, f[:min_inclusive]
    assert_equal 100, f[:max_inclusive]
    assert_equal 3, f[:total_digits]
  end

  def test_simple_type_with_list
    doc = parse(<<~XSD)
      <schema xmlns="http://www.w3.org/2001/XMLSchema">
        <simpleType name="Codes">
          <list itemType="string"/>
        </simpleType>
      </schema>
    XSD

    body = doc.types.first.body
    assert_kind_of SchemaForge::Schema::List, body
    assert_equal "string", body.item_type.local_name
  end

  def test_simple_type_with_union
    doc = parse(<<~XSD)
      <schema xmlns="http://www.w3.org/2001/XMLSchema">
        <simpleType name="U">
          <union memberTypes="int string"/>
        </simpleType>
      </schema>
    XSD

    body = doc.types.first.body
    assert_kind_of SchemaForge::Schema::Union, body
    assert_equal %w[int string], body.member_types.map(&:local_name)
  end

  def test_complex_type_with_sequence
    doc = parse(<<~XSD)
      <schema xmlns="http://www.w3.org/2001/XMLSchema">
        <complexType name="MyType4">
          <sequence>
            <element name="title" type="string"/>
            <element name="metadata" type="string" minOccurs="0"/>
          </sequence>
        </complexType>
      </schema>
    XSD

    ct = doc.types.first
    assert_kind_of SchemaForge::Schema::ComplexType, ct
    assert_equal "MyType4", ct.name
    seq = ct.content
    assert_kind_of SchemaForge::Schema::Sequence, seq
    assert_equal 2, seq.items.size
    title = seq.items.first
    assert_kind_of SchemaForge::Schema::Element, title
    assert_equal "title", title.name
    assert_equal 1, title.min_occurs
    assert_equal 1, title.max_occurs
    metadata = seq.items.last
    assert_equal 0, metadata.min_occurs
  end

  def test_complex_type_with_attributes
    doc = parse(<<~XSD)
      <schema xmlns="http://www.w3.org/2001/XMLSchema">
        <complexType name="MyType6">
          <attribute name="identifier" type="int"/>
          <attribute name="origin" type="string" use="required"/>
        </complexType>
      </schema>
    XSD

    ct = doc.types.first
    assert_equal 2, ct.attributes.size
    assert_equal "identifier", ct.attributes[0].name
    assert_equal :optional,    ct.attributes[0].use
    assert_equal :required,    ct.attributes[1].use
  end

  def test_complex_type_with_choice
    doc = parse(<<~XSD)
      <schema xmlns="http://www.w3.org/2001/XMLSchema">
        <complexType name="MyType11">
          <choice>
            <element name="option1" type="int"/>
            <element name="option2" type="string"/>
          </choice>
        </complexType>
      </schema>
    XSD

    ct = doc.types.first
    ch = ct.content
    assert_kind_of SchemaForge::Schema::Choice, ch
    assert_equal 2, ch.items.size
  end

  def test_sequence_with_max_occurs_unbounded
    doc = parse(<<~XSD)
      <schema xmlns="http://www.w3.org/2001/XMLSchema">
        <complexType name="MyType8">
          <sequence maxOccurs="unbounded">
            <element name="title" type="string"/>
          </sequence>
        </complexType>
      </schema>
    XSD

    seq = doc.types.first.content
    assert_equal 1, seq.min_occurs
    assert_equal :unbounded, seq.max_occurs
  end

  def test_simple_content_extension
    doc = parse(<<~XSD)
      <schema xmlns="http://www.w3.org/2001/XMLSchema">
        <complexType name="MyType7">
          <simpleContent>
            <extension base="string">
              <attribute type="string" name="origin" use="required"/>
            </extension>
          </simpleContent>
        </complexType>
      </schema>
    XSD

    ct = doc.types.first
    assert_equal :extension, ct.derivation
    assert_equal "string",   ct.base.local_name
    assert_equal SchemaForge::Parser::XSD_NS, ct.base.namespace
    assert_equal 1, ct.attributes.size
    assert_equal "origin", ct.attributes.first.name
    assert_equal :required, ct.attributes.first.use
  end

  def test_complex_content_extension
    doc = parse(<<~XSD)
      <schema xmlns="http://www.w3.org/2001/XMLSchema" xmlns:t="http://example.org/" targetNamespace="http://example.org/">
        <complexType name="Base">
          <attribute name="id" type="int"/>
        </complexType>
        <complexType name="Derived">
          <complexContent>
            <extension base="t:Base">
              <sequence>
                <element name="extra" type="string"/>
              </sequence>
              <attribute name="cost" type="double"/>
            </extension>
          </complexContent>
        </complexType>
      </schema>
    XSD

    derived = doc.types.last
    assert_equal :extension, derived.derivation
    assert_equal "Base", derived.base.local_name
    assert_equal "http://example.org/", derived.base.namespace
    assert_equal 1, derived.attributes.size
    assert_equal "cost", derived.attributes.first.name
    assert_kind_of SchemaForge::Schema::Sequence, derived.content
  end

  def test_top_level_group
    doc = parse(<<~XSD)
      <schema xmlns="http://www.w3.org/2001/XMLSchema">
        <group name="myGroup">
          <sequence>
            <element name="title" type="string"/>
          </sequence>
        </group>
      </schema>
    XSD

    g = doc.groups.first
    assert_equal "myGroup", g.name
    assert_kind_of SchemaForge::Schema::Sequence, g.content
  end

  def test_group_ref_in_sequence
    doc = parse(<<~XSD)
      <schema xmlns="http://www.w3.org/2001/XMLSchema" xmlns:t="http://example.org/" targetNamespace="http://example.org/">
        <group name="g1">
          <sequence><element name="a" type="string"/></sequence>
        </group>
        <complexType name="C">
          <sequence>
            <group ref="t:g1"/>
          </sequence>
        </complexType>
      </schema>
    XSD

    seq = doc.types.first.content
    ref = seq.items.first
    assert_kind_of SchemaForge::Schema::GroupRef, ref
    assert_equal "g1", ref.ref.local_name
    assert_equal "http://example.org/", ref.ref.namespace
  end

  def test_top_level_attribute_group
    doc = parse(<<~XSD)
      <schema xmlns="http://www.w3.org/2001/XMLSchema">
        <attributeGroup name="commonAttrs">
          <attribute name="id" type="int"/>
          <attribute name="name" type="string"/>
        </attributeGroup>
      </schema>
    XSD

    ag = doc.attribute_groups.first
    assert_equal "commonAttrs", ag.name
    assert_equal 2, ag.attributes.size
  end

  def test_attribute_group_ref_in_complex_type
    doc = parse(<<~XSD)
      <schema xmlns="http://www.w3.org/2001/XMLSchema" xmlns:t="http://example.org/" targetNamespace="http://example.org/">
        <attributeGroup name="ag">
          <attribute name="id" type="int"/>
        </attributeGroup>
        <complexType name="C">
          <attributeGroup ref="t:ag"/>
        </complexType>
      </schema>
    XSD

    ct = doc.types.first
    refs = ct.attribute_groups
    assert_equal 1, refs.size
    assert_kind_of SchemaForge::Schema::AttributeGroupRef, refs.first
    assert_equal "ag", refs.first.ref.local_name
  end

  def test_top_level_element_with_inline_complex_type
    doc = parse(<<~XSD)
      <schema xmlns="http://www.w3.org/2001/XMLSchema">
        <element name="TopLevel">
          <complexType>
            <attribute name="id" type="int"/>
          </complexType>
        </element>
      </schema>
    XSD

    el = doc.elements.first
    assert_equal "TopLevel", el.name
    assert_nil el.type_ref
    assert_kind_of SchemaForge::Schema::ComplexType, el.inline_type
    assert el.inline_type.anonymous
  end

  def test_attribute_with_inline_simple_type
    doc = parse(<<~XSD)
      <schema xmlns="http://www.w3.org/2001/XMLSchema">
        <complexType name="MyType6">
          <attribute name="code">
            <simpleType>
              <restriction base="string">
                <enumeration value="value1"/>
                <enumeration value="value2"/>
              </restriction>
            </simpleType>
          </attribute>
        </complexType>
      </schema>
    XSD

    a = doc.types.first.attributes.first
    assert_equal "code", a.name
    assert_nil a.type_ref
    assert_kind_of SchemaForge::Schema::SimpleType, a.inline_type
    assert a.inline_type.anonymous
    assert_equal %w[value1 value2], a.inline_type.body.facets[:enumeration]
  end

  def test_xs_any
    doc = parse(<<~XSD)
      <schema xmlns="http://www.w3.org/2001/XMLSchema">
        <complexType name="Wrap">
          <sequence>
            <any namespace="##any" processContents="lax"/>
          </sequence>
        </complexType>
      </schema>
    XSD

    item = doc.types.first.content.items.first
    assert_kind_of SchemaForge::Schema::Any, item
    assert_equal "##any", item.namespace
    assert_equal "lax",   item.process_contents
  end

  def test_annotation_documentation_and_appinfo
    doc = parse(<<~XSD)
      <schema xmlns="http://www.w3.org/2001/XMLSchema">
        <complexType name="MyType2">
          <annotation>
            <documentation>doc text</documentation>
            <appinfo>appinfo-myType2-appinfo</appinfo>
          </annotation>
          <attribute name="id" type="int"/>
        </complexType>
      </schema>
    XSD

    ct = doc.types.first
    assert_equal "doc text", ct.doc[:documentation]
    assert_equal "appinfo-myType2-appinfo", ct.doc[:appinfo]
  end

  def test_imports_and_includes
    doc = parse(<<~XSD)
      <schema xmlns="http://www.w3.org/2001/XMLSchema">
        <include schemaLocation="other.xsd"/>
        <import namespace="http://example.org/" schemaLocation="other-ns.xsd"/>
      </schema>
    XSD

    assert_equal 1, doc.includes.size
    assert_equal "other.xsd", doc.includes.first.schema_location
    assert_equal 1, doc.imports.size
    assert_equal "http://example.org/", doc.imports.first.namespace
    assert_equal "other-ns.xsd",        doc.imports.first.schema_location
  end
end
