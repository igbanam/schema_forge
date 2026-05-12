# frozen_string_literal: true

require "test_helper"

class ResolverTest < Minitest::Test
  S = SchemaForge::Schema

  def make_doc(types: [], elements: [], groups: [], attribute_groups: [], target_ns: "http://example.org/")
    S::Document.new(
      target_namespace: target_ns,
      namespaces: { "" => SchemaForge::Parser::XSD_NS, "t" => target_ns },
      types: types,
      elements: elements,
      groups: groups,
      attribute_groups: attribute_groups,
      imports: [],
      includes: []
    )
  end

  def make_complex(name, attributes: [], content: nil, base: nil, derivation: nil)
    S::ComplexType.new(
      name: name, anonymous: false, base: base, derivation: derivation,
      attributes: attributes, attribute_groups: [], content: content, mixed: false, doc: nil
    )
  end

  def make_element(name, type_ref:)
    S::Element.new(
      name: name, type_ref: type_ref, inline_type: nil,
      min_occurs: 1, max_occurs: 1, nillable: false, default: nil, fixed: nil, doc: nil
    )
  end

  def test_resolve_known_type_ref
    foo = make_complex("Foo")
    ref = S::TypeRef.new(namespace: "http://example.org/", local_name: "Foo")
    bar = make_complex("Bar", content: S::Sequence.new(
      items: [make_element("f", type_ref: ref)],
      min_occurs: 1, max_occurs: 1
    ))
    doc = make_doc(types: [foo, bar])

    resolved = SchemaForge::Resolver.resolve(doc)
    refute_nil resolved
  end

  def test_unresolvable_type_ref_raises
    ref = S::TypeRef.new(namespace: "http://example.org/", local_name: "Missing")
    bar = make_complex("Bar", content: S::Sequence.new(
      items: [make_element("f", type_ref: ref)],
      min_occurs: 1, max_occurs: 1
    ))
    doc = make_doc(types: [bar])

    err = assert_raises(SchemaForge::ResolveError) { SchemaForge::Resolver.resolve(doc) }
    assert_match(/Missing/, err.message)
  end

  def test_builtin_type_refs_pass
    ref = S::TypeRef.new(namespace: SchemaForge::Parser::XSD_NS, local_name: "string")
    bar = make_complex("Bar", content: S::Sequence.new(
      items: [make_element("f", type_ref: ref)],
      min_occurs: 1, max_occurs: 1
    ))
    doc = make_doc(types: [bar])

    SchemaForge::Resolver.resolve(doc) # does not raise
  end

  def test_promotes_anonymous_simple_type_in_attribute
    str_ref = S::TypeRef.new(namespace: SchemaForge::Parser::XSD_NS, local_name: "string")
    restriction = S::Restriction.new(base: str_ref, facets: { enumeration: %w[a b] })
    inline = S::SimpleType.new(name: nil, anonymous: true, body: restriction, doc: nil)
    attr = S::Attribute.new(name: "code", type_ref: nil, inline_type: inline,
                            use: :optional, default: nil, fixed: nil, doc: nil)
    parent = make_complex("MyType6", attributes: [attr])
    doc = make_doc(types: [parent])

    resolved = SchemaForge::Resolver.resolve(doc)
    promoted = resolved.types.find { |t| t.name == "MyType6_CodeAttr" }
    refute_nil promoted, "expected anonymous type promoted to MyType6_CodeAttr"
    refute promoted.anonymous

    new_attr = resolved.types.find { |t| t.name == "MyType6" }.attributes.first
    assert_nil new_attr.inline_type
    assert_equal "MyType6_CodeAttr", new_attr.type_ref.local_name
  end

  def test_promotes_anonymous_complex_type_in_top_level_element
    int_ref = S::TypeRef.new(namespace: SchemaForge::Parser::XSD_NS, local_name: "int")
    inline_attr = S::Attribute.new(name: "x", type_ref: int_ref, inline_type: nil,
                                   use: :optional, default: nil, fixed: nil, doc: nil)
    inline = S::ComplexType.new(name: nil, anonymous: true, base: nil, derivation: nil,
                                attributes: [inline_attr], attribute_groups: [],
                                content: nil, mixed: false, doc: nil)
    el = S::Element.new(name: "TopLevel", type_ref: nil, inline_type: inline,
                        min_occurs: 1, max_occurs: 1, nillable: false,
                        default: nil, fixed: nil, doc: nil)
    doc = make_doc(elements: [el])

    resolved = SchemaForge::Resolver.resolve(doc)
    promoted = resolved.types.find { |t| t.name == "TopLevel" }
    refute_nil promoted
    refute promoted.anonymous
    new_el = resolved.elements.first
    assert_nil new_el.inline_type
    assert_equal "TopLevel", new_el.type_ref.local_name
  end

  def test_complex_content_extension_flattens_base_attributes
    int_ref = S::TypeRef.new(namespace: SchemaForge::Parser::XSD_NS, local_name: "int")
    base_attr = S::Attribute.new(name: "id", type_ref: int_ref, inline_type: nil,
                                 use: :optional, default: nil, fixed: nil, doc: nil)
    base = make_complex("Base", attributes: [base_attr])

    dbl_ref = S::TypeRef.new(namespace: SchemaForge::Parser::XSD_NS, local_name: "double")
    derived_attr = S::Attribute.new(name: "cost", type_ref: dbl_ref, inline_type: nil,
                                    use: :optional, default: nil, fixed: nil, doc: nil)
    derived = S::ComplexType.new(
      name: "Derived", anonymous: false,
      base: S::TypeRef.new(namespace: "http://example.org/", local_name: "Base"),
      derivation: :extension,
      attributes: [derived_attr], attribute_groups: [], content: nil, mixed: false, doc: nil
    )

    doc = make_doc(types: [base, derived])
    resolved = SchemaForge::Resolver.resolve(doc)
    flat = resolved.types.find { |t| t.name == "Derived" }
    names = flat.attributes.map(&:name)
    assert_equal %w[id cost], names
  end

  def test_group_ref_expanded_into_sequence
    str_ref = S::TypeRef.new(namespace: SchemaForge::Parser::XSD_NS, local_name: "string")
    x_elem = S::Element.new(name: "x", type_ref: str_ref, inline_type: nil,
                            min_occurs: 1, max_occurs: 1, nillable: false,
                            default: nil, fixed: nil, doc: nil)
    g = S::Group.new(name: "g1", content: S::Sequence.new(
      items: [x_elem],
      min_occurs: 1, max_occurs: 1
    ))
    g1_ref = S::TypeRef.new(namespace: "http://example.org/", local_name: "g1")
    ct = make_complex("C", content: S::Sequence.new(
      items: [S::GroupRef.new(ref: g1_ref, min_occurs: 1, max_occurs: 1)],
      min_occurs: 1, max_occurs: 1
    ))
    doc = make_doc(types: [ct], groups: [g])
    resolved = SchemaForge::Resolver.resolve(doc)
    flat = resolved.types.find { |t| t.name == "C" }
    items = flat.content.items
    assert_equal 1, items.size
    assert_kind_of S::Element, items.first
    assert_equal "x", items.first.name
  end

  def test_attribute_group_ref_expanded_into_complex_type
    int_ref = S::TypeRef.new(namespace: SchemaForge::Parser::XSD_NS, local_name: "int")
    ag_attr = S::Attribute.new(name: "id", type_ref: int_ref, inline_type: nil,
                               use: :optional, default: nil, fixed: nil, doc: nil)
    ag = S::AttributeGroup.new(name: "ag", attributes: [ag_attr], attribute_groups: [])
    ag_ref = S::TypeRef.new(namespace: "http://example.org/", local_name: "ag")
    ct = S::ComplexType.new(
      name: "C", anonymous: false, base: nil, derivation: nil,
      attributes: [],
      attribute_groups: [S::AttributeGroupRef.new(ref: ag_ref)],
      content: nil, mixed: false, doc: nil
    )
    doc = make_doc(types: [ct], attribute_groups: [ag])
    resolved = SchemaForge::Resolver.resolve(doc)
    flat = resolved.types.find { |t| t.name == "C" }
    assert_equal %w[id], flat.attributes.map(&:name)
  end
end
