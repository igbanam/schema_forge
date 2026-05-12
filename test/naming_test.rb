# frozen_string_literal: true

require "test_helper"

class NamingTest < Minitest::Test
  N = SchemaForge::Naming

  def test_pascal_case
    assert_equal "MyType",   N.pascal_case("myType")
    assert_equal "MyType1",  N.pascal_case("myType1")
    assert_equal "TopLevel", N.pascal_case("TopLevel")
    assert_equal "MyAttr",   N.pascal_case("my_attr")
    assert_equal "Class_",   N.pascal_case("class")
  end

  def test_snake_case
    assert_equal "my_type",      N.snake_case("myType")
    assert_equal "last_updated", N.snake_case("LastUpdated")
    assert_equal "code",         N.snake_case("code")
    assert_equal "class_",       N.snake_case("class")
  end

  def test_attr_field_suffix
    assert_equal "code_attr",         N.attr_field("code")
    assert_equal "last_updated_attr", N.attr_field("LastUpdated")
  end
end
