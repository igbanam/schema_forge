# frozen_string_literal: true

module SchemaForge
  module Naming
    RUBY_KEYWORDS = %w[
      BEGIN END alias and begin break case class def defined? do else elsif end
      ensure false for if in module next nil not or redo rescue retry return self
      super then true undef unless until when while yield
    ].freeze

    module_function

    def pascal_case(name)
      keyword = RUBY_KEYWORDS.include?(name.to_s)
      base = name.to_s.split(/[^A-Za-z0-9]/).reject(&:empty?).map { |s| s[0].to_s.upcase + s[1..].to_s }.join
      base = "_" if base.empty?
      keyword ? "#{base}_" : base
    end

    def snake_case(name)
      s = name.to_s
              .gsub(/([A-Z]+)([A-Z][a-z])/, '\1_\2')
              .gsub(/([a-z\d])([A-Z])/, '\1_\2')
              .tr("-", "_")
              .downcase
      append_underscore_if_keyword(s)
    end

    def attr_field(name)
      "#{snake_case(name).chomp('_')}_attr"
    end

    def append_underscore_if_keyword(name)
      RUBY_KEYWORDS.include?(name) ? "#{name}_" : name
    end
  end
end
