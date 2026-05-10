# frozen_string_literal: true

require "test_helper"

class ResolverTest < Minitest::Test
  S = Crucible::Schema

  def make_doc(types: [], elements: [], groups: [], attribute_groups: [], target_ns: "http://example.org/")
    S::Document.new(
      target_namespace: target_ns,
      namespaces: { "" => Crucible::Parser::XSD_NS, "t" => target_ns },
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

    resolved = Crucible::Resolver.resolve(doc)
    refute_nil resolved
  end

  def test_unresolvable_type_ref_raises
    ref = S::TypeRef.new(namespace: "http://example.org/", local_name: "Missing")
    bar = make_complex("Bar", content: S::Sequence.new(
      items: [make_element("f", type_ref: ref)],
      min_occurs: 1, max_occurs: 1
    ))
    doc = make_doc(types: [bar])

    err = assert_raises(Crucible::ResolveError) { Crucible::Resolver.resolve(doc) }
    assert_match(/Missing/, err.message)
  end

  def test_builtin_type_refs_pass
    ref = S::TypeRef.new(namespace: Crucible::Parser::XSD_NS, local_name: "string")
    bar = make_complex("Bar", content: S::Sequence.new(
      items: [make_element("f", type_ref: ref)],
      min_occurs: 1, max_occurs: 1
    ))
    doc = make_doc(types: [bar])

    Crucible::Resolver.resolve(doc) # does not raise
  end

  def test_promotes_anonymous_simple_type_in_attribute
    str_ref = S::TypeRef.new(namespace: Crucible::Parser::XSD_NS, local_name: "string")
    restriction = S::Restriction.new(base: str_ref, facets: { enumeration: %w[a b] })
    inline = S::SimpleType.new(name: nil, anonymous: true, body: restriction, doc: nil)
    attr = S::Attribute.new(name: "code", type_ref: nil, inline_type: inline,
                            use: :optional, default: nil, fixed: nil, doc: nil)
    parent = make_complex("MyType6", attributes: [attr])
    doc = make_doc(types: [parent])

    resolved = Crucible::Resolver.resolve(doc)
    promoted = resolved.types.find { |t| t.name == "MyType6_CodeAttr" }
    refute_nil promoted, "expected anonymous type promoted to MyType6_CodeAttr"
    refute promoted.anonymous

    new_attr = resolved.types.find { |t| t.name == "MyType6" }.attributes.first
    assert_nil new_attr.inline_type
    assert_equal "MyType6_CodeAttr", new_attr.type_ref.local_name
  end

  def test_promotes_anonymous_complex_type_in_top_level_element
    int_ref = S::TypeRef.new(namespace: Crucible::Parser::XSD_NS, local_name: "int")
    inline_attr = S::Attribute.new(name: "x", type_ref: int_ref, inline_type: nil,
                                   use: :optional, default: nil, fixed: nil, doc: nil)
    inline = S::ComplexType.new(name: nil, anonymous: true, base: nil, derivation: nil,
                                attributes: [inline_attr], attribute_groups: [],
                                content: nil, mixed: false, doc: nil)
    el = S::Element.new(name: "TopLevel", type_ref: nil, inline_type: inline,
                        min_occurs: 1, max_occurs: 1, nillable: false,
                        default: nil, fixed: nil, doc: nil)
    doc = make_doc(elements: [el])

    resolved = Crucible::Resolver.resolve(doc)
    promoted = resolved.types.find { |t| t.name == "TopLevel" }
    refute_nil promoted
    refute promoted.anonymous
    new_el = resolved.elements.first
    assert_nil new_el.inline_type
    assert_equal "TopLevel", new_el.type_ref.local_name
  end
end
