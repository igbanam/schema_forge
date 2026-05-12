# frozen_string_literal: true

require "test_helper"

class HooksTest < Minitest::Test
  S = SchemaForge::Schema

  class CountingHook < SchemaForge::Hooks::Base
    attr_reader :seen

    def initialize
      super
      @seen = []
    end

    def on_generate(type, _generator)
      @seen << type.name
      true
    end

    def on_emit_source(source)
      "#prefix\n#{source}"
    end
  end

  def doc_with(*types)
    S::Document.new(
      target_namespace: nil,
      namespaces: {},
      types: types,
      elements: [],
      groups: [],
      attribute_groups: [],
      imports: [],
      includes: []
    )
  end

  def complex_type_c
    S::ComplexType.new(
      name: "C",
      anonymous: false,
      base: nil,
      derivation: nil,
      attributes: [],
      attribute_groups: [],
      content: nil,
      mixed: false,
      doc: nil
    )
  end

  def test_on_generate_called_for_each_type
    hook = CountingHook.new
    SchemaForge::Generator.new(module_name: "Schema", hooks: hook).emit(doc_with(complex_type_c))
    assert_equal ["C"], hook.seen
  end

  def test_on_emit_source_can_transform_output
    hook = CountingHook.new
    out = SchemaForge::Generator.new(module_name: "Schema", hooks: hook).emit(doc_with(complex_type_c))
    assert out.start_with?("#prefix\n")
  end
end
