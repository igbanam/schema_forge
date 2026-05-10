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
end
