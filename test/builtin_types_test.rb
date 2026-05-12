# frozen_string_literal: true

require "test_helper"

class BuiltinTypesTest < Minitest::Test
  XSD_NS = "http://www.w3.org/2001/XMLSchema"

  def test_string_types_map_to_string
    %w[string anyURI QName NOTATION normalizedString token language Name NCName ID IDREF IDREFS ENTITY ENTITIES NMTOKEN
       NMTOKENS].each do |t|
      assert_equal "String", SchemaForge::BuiltinTypes.ruby_type_for(XSD_NS, t), "expected #{t} -> String"
    end
  end

  def test_integer_types_map_to_integer
    %w[byte short int long integer negativeInteger nonNegativeInteger nonPositiveInteger positiveInteger unsignedByte
       unsignedShort unsignedInt unsignedLong].each do |t|
      assert_equal "Integer", SchemaForge::BuiltinTypes.ruby_type_for(XSD_NS, t), "expected #{t} -> Integer"
    end
  end

  def test_float_types_map_to_float
    %w[decimal float double].each do |t|
      assert_equal "Float", SchemaForge::BuiltinTypes.ruby_type_for(XSD_NS, t)
    end
  end

  def test_binary_types_map_to_string
    %w[base64Binary hexBinary].each do |t|
      assert_equal "String", SchemaForge::BuiltinTypes.ruby_type_for(XSD_NS, t)
    end
  end

  def test_date_types_map_to_string
    %w[date dateTime time duration gDay gMonth gMonthDay gYear gYearMonth].each do |t|
      assert_equal "String", SchemaForge::BuiltinTypes.ruby_type_for(XSD_NS, t)
    end
  end

  def test_boolean_maps_to_object
    assert_equal "Object", SchemaForge::BuiltinTypes.ruby_type_for(XSD_NS, "boolean")
  end

  def test_unknown_returns_nil
    assert_nil SchemaForge::BuiltinTypes.ruby_type_for(XSD_NS, "notARealType")
  end

  def test_non_xsd_namespace_returns_nil
    assert_nil SchemaForge::BuiltinTypes.ruby_type_for("http://example.org/", "string")
  end

  def test_builtin?
    assert SchemaForge::BuiltinTypes.builtin?(XSD_NS, "string")
    refute SchemaForge::BuiltinTypes.builtin?("http://example.org/", "string")
    refute SchemaForge::BuiltinTypes.builtin?(XSD_NS, "notARealType")
  end
end
