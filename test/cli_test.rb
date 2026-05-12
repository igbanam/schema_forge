# frozen_string_literal: true

require "test_helper"
require "open3"
require "tmpdir"

class CliTest < Minitest::Test
  ROOT = File.expand_path("..", __dir__)
  EXE  = File.join(ROOT, "exe", "schema_forge")

  def run_cli(*)
    env = { "BUNDLE_GEMFILE" => File.join(ROOT, "Gemfile") }
    Open3.capture3(env, "bundle", "exec", "ruby", "-I#{ROOT}/lib", EXE, *)
  end

  def test_help_prints_usage
    out, _err, status = run_cli("--help")
    assert status.success?
    assert_includes out, "Usage:"
  end

  def test_version_prints
    out, _err, status = run_cli("--version")
    assert status.success?
    assert_match(/\d+\.\d+\.\d+/, out)
  end

  def test_generates_for_input_file
    Dir.mktmpdir do |dir|
      input = File.join(dir, "x.xsd")
      File.write(input, %(<schema xmlns="http://www.w3.org/2001/XMLSchema"><complexType name="X"/></schema>))
      _out, _err, status = run_cli(input, "--out", dir, "--module", "Schema")
      assert status.success?
      assert File.exist?(File.join(dir, "x.rb"))
    end
  end
end
