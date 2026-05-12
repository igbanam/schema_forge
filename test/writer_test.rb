# frozen_string_literal: true

require "test_helper"
require "tmpdir"

class WriterTest < Minitest::Test
  def test_writes_file_with_basename
    Dir.mktmpdir do |dir|
      path = SchemaForge::Writer.write(dir, "example.xsd", "module X\nend\n")
      assert_equal File.join(dir, "example.rb"), path
      assert_equal "module X\nend\n", File.read(path)
    end
  end

  def test_creates_directory_if_missing
    Dir.mktmpdir do |dir|
      sub = File.join(dir, "nested", "deep")
      SchemaForge::Writer.write(sub, "x.xsd", "x")
      assert File.exist?(File.join(sub, "x.rb"))
    end
  end
end
