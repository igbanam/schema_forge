# frozen_string_literal: true

require "test_helper"

class ParserTest < Minitest::Test
  def parse(xsd)
    Crucible::Parser.parse(xsd, base_path: ".")
  end

  def test_empty_schema_returns_document
    doc = parse(<<~XSD)
      <schema xmlns="http://www.w3.org/2001/XMLSchema"
              targetNamespace="http://example.org/"/>
    XSD

    assert_kind_of Crucible::Schema::Document, doc
    assert_equal "http://example.org/", doc.target_namespace
    assert_equal [], doc.types
    assert_equal [], doc.elements
  end

  def test_namespaces_captured
    doc = parse(<<~XSD)
      <schema xmlns="http://www.w3.org/2001/XMLSchema"
              xmlns:here="http://example.org/"
              targetNamespace="http://example.org/"/>
    XSD

    assert_equal "http://example.org/", doc.namespaces["here"]
  end

  def test_no_target_namespace
    doc = parse(<<~XSD)
      <schema xmlns="http://www.w3.org/2001/XMLSchema"/>
    XSD

    assert_nil doc.target_namespace
  end

  def test_malformed_xml_raises_parse_error
    assert_raises(Crucible::ParseError) { parse("<schema") }
  end
end
