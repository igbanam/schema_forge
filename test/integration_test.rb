# frozen_string_literal: true

require "test_helper"
require "tempfile"

class IntegrationTest < Minitest::Test
  FIXTURES = File.expand_path("fixtures", __dir__)

  def test_base64_xsd_matches_golden
    input  = File.join(FIXTURES, "xsd", "base64.xsd")
    golden = File.join(FIXTURES, "ruby", "base64.rb")

    actual = Crucible.generate_string(input: input, module_name: "Schema")
    expected = File.read(golden)
    assert_equal expected, actual, diff_msg(expected, actual)
  end

  def test_generation_is_deterministic
    input = File.join(FIXTURES, "xsd", "base64.xsd")
    a = Crucible.generate_string(input: input, module_name: "Schema")
    b = Crucible.generate_string(input: input, module_name: "Schema")
    assert_equal a, b, "generator output should be byte-identical across runs"
  end

  private

  def diff_msg(expected, actual)
    e = Tempfile.new("expected")
    a = Tempfile.new("actual")
    e.write(expected)
    e.close
    a.write(actual)
    a.close
    diff = `diff -u #{e.path} #{a.path}`
    "Generated output diverged from golden:\n#{diff}"
  ensure
    e&.unlink
    a&.unlink
  end
end
