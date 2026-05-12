# frozen_string_literal: true

require "test_helper"

class VersionTest < Minitest::Test
  def test_version_constant_defined
    refute_nil SchemaForge::VERSION
    assert_match(/\A\d+\.\d+\.\d+\z/, SchemaForge::VERSION)
  end
end
