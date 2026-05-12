# frozen_string_literal: true

require "test_helper"

class LoaderTest < Minitest::Test
  FIXTURES = File.expand_path("fixtures/load", __dir__)

  def test_load_single_file_returns_document
    doc = SchemaForge::Loader.load(File.join(FIXTURES, "included.xsd"))
    assert_equal 1, doc.types.size
    assert_equal "Inc", doc.types.first.name
  end

  def test_local_include_merges_types
    doc = SchemaForge::Loader.load(File.join(FIXTURES, "main.xsd"))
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
    doc = SchemaForge::Loader.load(cycle_a)
    names = doc.types.map(&:name).sort
    assert_equal %w[A B], names
  ensure
    FileUtils.rm_f(cycle_a)
    FileUtils.rm_f(cycle_b)
  end

  def test_local_import_loads_separate_namespace
    main = File.join(FIXTURES, "main_with_import.xsd")
    other = File.join(FIXTURES, "other_ns.xsd")
    File.write(main, <<~XSD)
      <schema xmlns="http://www.w3.org/2001/XMLSchema">
        <import namespace="http://other.org/" schemaLocation="other_ns.xsd"/>
        <complexType name="Main"/>
      </schema>
    XSD
    File.write(other, <<~XSD)
      <schema xmlns="http://www.w3.org/2001/XMLSchema" targetNamespace="http://other.org/">
        <complexType name="Other"/>
      </schema>
    XSD

    doc = SchemaForge::Loader.load(main)
    names = doc.types.map(&:name).sort
    assert_equal %w[Main Other], names
  ensure
    FileUtils.rm_f(main)
    FileUtils.rm_f(other)
  end

  def test_remote_fetch
    require "webmock/minitest"
    WebMock.enable!
    WebMock.stub_request(:get, "http://example.org/remote.xsd").to_return(
      status: 200,
      body: %(<schema xmlns="http://www.w3.org/2001/XMLSchema"><complexType name="Remote"/></schema>),
      headers: { "Content-Type" => "application/xml" }
    )

    doc = SchemaForge::Loader.load("http://example.org/remote.xsd")
    assert_equal "Remote", doc.types.first.name
  ensure
    WebMock.disable! if defined?(WebMock)
  end

  def test_remote_fetch_disabled_raises
    require "webmock/minitest"
    WebMock.enable!

    assert_raises(SchemaForge::FetchError) do
      SchemaForge::Loader.load("http://example.org/x.xsd", fetch_remote: false)
    end
  ensure
    WebMock.disable! if defined?(WebMock)
  end
end
