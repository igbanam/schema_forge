# frozen_string_literal: true

require "test_helper"

class SchemaTest < Minitest::Test
  S = SchemaForge::Schema

  def test_document_constructed
    doc = S::Document.new(
      target_namespace: "http://example.org/",
      namespaces: { "here" => "http://example.org/" },
      types: [],
      elements: [],
      groups: [],
      attribute_groups: [],
      imports: [],
      includes: []
    )
    assert_equal "http://example.org/", doc.target_namespace
  end

  def test_complex_type_constructed
    ct = S::ComplexType.new(
      name: "Foo", anonymous: false, base: nil, derivation: nil,
      attributes: [], attribute_groups: [], content: nil, mixed: false, doc: nil
    )
    assert_equal "Foo", ct.name
  end

  def test_simple_type_constructed
    st = S::SimpleType.new(name: "Bar", anonymous: false, body: nil, doc: nil)
    assert_equal "Bar", st.name
  end

  def test_element_constructed
    el = S::Element.new(
      name: "title", type_ref: nil, inline_type: nil,
      min_occurs: 1, max_occurs: 1, nillable: false, default: nil, fixed: nil, doc: nil
    )
    assert_equal "title", el.name
  end

  def test_attribute_constructed
    a = S::Attribute.new(
      name: "code", type_ref: nil, inline_type: nil,
      use: :optional, default: nil, fixed: nil, doc: nil
    )
    assert_equal :optional, a.use
  end

  def test_sequence_constructed
    seq = S::Sequence.new(items: [], min_occurs: 1, max_occurs: 1)
    assert_equal [], seq.items
  end

  def test_choice_constructed
    ch = S::Choice.new(items: [], min_occurs: 1, max_occurs: 1)
    assert_equal [], ch.items
  end

  def test_group_constructed
    g = S::Group.new(name: "G", content: nil)
    assert_equal "G", g.name
  end

  def test_group_ref_constructed
    gr = S::GroupRef.new(ref: nil, min_occurs: 1, max_occurs: 1)
    assert_nil gr.ref
  end

  def test_attribute_group_constructed
    ag = S::AttributeGroup.new(name: "AG", attributes: [], attribute_groups: [])
    assert_equal "AG", ag.name
  end

  def test_attribute_group_ref_constructed
    agr = S::AttributeGroupRef.new(ref: nil)
    assert_nil agr.ref
  end

  def test_restriction_constructed
    r = S::Restriction.new(base: nil, facets: { length: 10 })
    assert_equal 10, r.facets[:length]
  end

  def test_list_constructed
    l = S::List.new(item_type: nil)
    assert_nil l.item_type
  end

  def test_union_constructed
    u = S::Union.new(member_types: [])
    assert_equal [], u.member_types
  end

  def test_type_ref_constructed
    tr = S::TypeRef.new(namespace: "http://example.org/", local_name: "Foo")
    assert_equal "Foo", tr.local_name
  end

  def test_any_constructed
    a = S::Any.new(namespace: nil, process_contents: nil, min_occurs: 0, max_occurs: 1)
    assert_equal 0, a.min_occurs
  end

  def test_import_constructed
    i = S::Import.new(namespace: "http://example.org/", schema_location: "foo.xsd")
    assert_equal "foo.xsd", i.schema_location
  end

  def test_include_constructed
    i = S::Include.new(schema_location: "foo.xsd")
    assert_equal "foo.xsd", i.schema_location
  end

  def test_extension_constructed
    e = S::Extension.new(base: nil, content: nil, attributes: [], attribute_groups: [])
    assert_nil e.base
  end
end
