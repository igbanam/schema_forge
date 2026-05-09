# frozen_string_literal: true

require "test_helper"

class ErrorsTest < Minitest::Test
  def test_base_error_class_exists
    assert Crucible::Error < StandardError
  end

  def test_parse_error_inherits
    assert Crucible::ParseError < Crucible::Error
  end

  def test_resolve_error_inherits
    assert Crucible::ResolveError < Crucible::Error
  end

  def test_fetch_error_inherits
    assert Crucible::FetchError < Crucible::Error
  end

  def test_generate_error_inherits
    assert Crucible::GenerateError < Crucible::Error
  end

  def test_error_carries_source_path
    err = Crucible::ParseError.new("boom", source: "/tmp/foo.xsd")
    assert_equal "/tmp/foo.xsd", err.source
    assert_equal "boom", err.message
  end
end
