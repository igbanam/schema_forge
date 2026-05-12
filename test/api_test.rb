# frozen_string_literal: true

require "test_helper"
require "tmpdir"
require "fileutils"

class ApiTest < Minitest::Test
  FIXTURES = File.expand_path("fixtures/api", __dir__)

  def setup
    FileUtils.mkdir_p(FIXTURES)
    @input = File.join(FIXTURES, "small.xsd")
    File.write(@input, <<~XSD)
      <schema xmlns="http://www.w3.org/2001/XMLSchema">
        <complexType name="Tiny">
          <attribute name="id" type="int"/>
        </complexType>
      </schema>
    XSD
  end

  def teardown
    FileUtils.rm_rf(FIXTURES)
  end

  def test_generate_string_returns_ruby_source
    src = SchemaForge.generate_string(input: @input, module_name: "Schema")
    assert_includes src, "module Schema"
    assert_includes src, "Tiny"
  end

  def test_generate_writes_file
    Dir.mktmpdir do |dir|
      SchemaForge.generate(input: @input, output: dir, module_name: "Schema")
      assert File.exist?(File.join(dir, "small.rb"))
    end
  end

  def test_generate_handles_directory_input
    Dir.mktmpdir do |dir|
      SchemaForge.generate(input: FIXTURES, output: dir, module_name: "Schema")
      assert File.exist?(File.join(dir, "small.rb"))
    end
  end
end
