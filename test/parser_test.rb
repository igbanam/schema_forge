# frozen_string_literal: true

require "test_helper"

class ParserTest < Minitest::Test
  def parse(xsd)
    Crucible::Parser.parse(xsd, base_path: ".")
  end

  def test_empty_schema_returns_document
    doc = parse(<<~XSD)
      <schema xmlns="http://www.w3.org/2001/XMLSchema"
              targetNamespace="http://example.org/"/>
    XSD

    assert_kind_of Crucible::Schema::Document, doc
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
    assert_raises(Crucible::ParseError) { parse("<schema") }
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
    assert_kind_of Crucible::Schema::SimpleType, st
    assert_equal "MyType1", st.name
    refute st.anonymous
    assert_kind_of Crucible::Schema::Restriction, st.body
    assert_equal "base64Binary", st.body.base.local_name
    assert_equal Crucible::Parser::XSD_NS, st.body.base.namespace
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
    assert_kind_of Crucible::Schema::List, body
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
    assert_kind_of Crucible::Schema::Union, body
    assert_equal %w[int string], body.member_types.map(&:local_name)
  end
end
