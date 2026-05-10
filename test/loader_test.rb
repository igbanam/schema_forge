# frozen_string_literal: true

require "test_helper"

class LoaderTest < Minitest::Test
  FIXTURES = File.expand_path("fixtures/load", __dir__)

  def test_load_single_file_returns_document
    doc = Crucible::Loader.load(File.join(FIXTURES, "included.xsd"))
    assert_equal 1, doc.types.size
    assert_equal "Inc", doc.types.first.name
  end

  def test_local_include_merges_types
    doc = Crucible::Loader.load(File.join(FIXTURES, "main.xsd"))
    names = doc.types.map(&:name)
    assert_includes names, "Main"
    assert_includes names, "Inc"
  end

  def test_include_cycle_handled
    cycle_a = File.join(FIXTURES, "cycle_a.xsd")
    cycle_b = File.join(FIXTURES, "cycle_b.xsd")
    xsd_a = '<schema xmlns="http://www.w3.org/2001/XMLSchema">' \
            '<include schemaLocation="cycle_b.xsd"/><complexType name="A"/></schema>'
    xsd_b = '<schema xmlns="http://www.w3.org/2001/XMLSchema">' \
            '<include schemaLocation="cycle_a.xsd"/><complexType name="B"/></schema>'
    File.write(cycle_a, xsd_a)
    File.write(cycle_b, xsd_b)
    doc = Crucible::Loader.load(cycle_a)
    names = doc.types.map(&:name).sort
    assert_equal %w[A B], names
  ensure
    FileUtils.rm_f(cycle_a)
    FileUtils.rm_f(cycle_b)
  end
end
