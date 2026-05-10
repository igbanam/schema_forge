# frozen_string_literal: true

require "nokogiri"

module Crucible
  class Parser
    XSD_NS = "http://www.w3.org/2001/XMLSchema"

    def self.parse(source, base_path:)
      new(source, base_path: base_path).parse
    end

    def initialize(source, base_path:)
      @source = source
      @base_path = base_path
    end

    def parse
      doc = Nokogiri::XML(@source, &:strict)
      schema_node = doc.root
      unless schema_node && schema_node.name == "schema"
        raise ParseError.new("missing <schema> root",
                             source: @base_path)
      end

      Schema::Document.new(
        target_namespace: schema_node["targetNamespace"],
        namespaces: schema_node.namespaces.transform_keys { |k| k.sub(/\Axmlns:?/, "") },
        types: [],
        elements: [],
        groups: [],
        attribute_groups: [],
        imports: [],
        includes: []
      )
    rescue Nokogiri::XML::SyntaxError => e
      raise ParseError.new(e.message, source: @base_path)
    end
  end
end
