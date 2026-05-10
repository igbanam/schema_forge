# frozen_string_literal: true

module Crucible
  class Resolver
    def self.resolve(doc)
      new(doc).resolve
    end

    def initialize(doc)
      @doc = doc
      @types_by_qname = build_index
    end

    def resolve
      check_all_type_refs
      @doc
    end

    private

    def build_index
      idx = {}
      @doc.types.each { |t| idx[[@doc.target_namespace, t.name]] = t }
      idx
    end

    def check_all_type_refs
      @doc.types.each    { |t| walk(t) }
      @doc.elements.each { |e| walk_element(e) }
    end

    def walk(node)
      case node
      when Schema::ComplexType
        check_ref(node.base) if node.base
        node.attributes.each { |a| walk_attribute(a) }
        walk_content(node.content) if node.content
      when Schema::SimpleType
        walk_simple_body(node.body) if node.body
      end
    end

    def walk_content(node)
      case node
      when Schema::Sequence, Schema::Choice
        node.items.each { |item| walk_particle(item) }
      end
    end

    def walk_particle(node)
      case node
      when Schema::Element                  then walk_element(node)
      when Schema::Sequence, Schema::Choice then walk_content(node)
      when Schema::GroupRef, Schema::Any    then nil
      end
    end

    def walk_element(elem)
      check_ref(elem.type_ref) if elem.type_ref
      walk(elem.inline_type)   if elem.inline_type
    end

    def walk_attribute(attr)
      check_ref(attr.type_ref) if attr.type_ref
      walk(attr.inline_type)   if attr.inline_type
    end

    def walk_simple_body(body)
      case body
      when Schema::Restriction then check_restriction(body)
      when Schema::List        then check_list(body)
      when Schema::Union       then check_union(body)
      end
    end

    def check_restriction(body)
      check_ref(body.base) if body.base
    end

    def check_list(body)
      check_ref(body.item_type) if body.item_type.is_a?(Schema::TypeRef)
    end

    def check_union(body)
      body.member_types.each { |member| check_ref(member) if member.is_a?(Schema::TypeRef) }
    end

    def check_ref(ref)
      return if ref.nil?
      return if BuiltinTypes.builtin?(ref.namespace, ref.local_name)
      return if @types_by_qname.key?([ref.namespace, ref.local_name])

      raise ResolveError.new("unresolved type reference: {#{ref.namespace}}#{ref.local_name}", source: nil)
    end
  end
end
