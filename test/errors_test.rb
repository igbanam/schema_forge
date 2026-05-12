# frozen_string_literal: true

require "test_helper"

class ErrorsTest < Minitest::Test
  def test_base_error_class_exists
    assert SchemaForge::Error < StandardError
  end

  def test_parse_error_inherits
    assert SchemaForge::ParseError < SchemaForge::Error
  end

  def test_resolve_error_inherits
    assert SchemaForge::ResolveError < SchemaForge::Error
  end

  def test_fetch_error_inherits
    assert SchemaForge::FetchError < SchemaForge::Error
  end

  def test_generate_error_inherits
    assert SchemaForge::GenerateError < SchemaForge::Error
  end

  def test_error_carries_source_path
    err = SchemaForge::ParseError.new("boom", source: "/tmp/foo.xsd")
    assert_equal "/tmp/foo.xsd", err.source
    assert_equal "boom", err.message
  end
end
