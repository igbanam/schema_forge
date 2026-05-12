# frozen_string_literal: true

require "uri"
require "net/http"

module SchemaForge
  class Loader
    Accumulators = Struct.new(:types, :elements, :groups, :attribute_groups)

    def self.load(path_or_uri, fetch_remote: true)
      new(fetch_remote: fetch_remote).load(path_or_uri)
    end

    def initialize(fetch_remote: true)
      @fetch_remote = fetch_remote
      @visited = {}
    end

    def load(path_or_uri)
      doc = load_one(path_or_uri)
      merge_includes(doc, base_for(path_or_uri))
    end

    private

    def load_one(path_or_uri)
      key = canonicalize(path_or_uri)
      return nil if @visited.key?(key)

      @visited[key] = true
      source = read(path_or_uri)
      Parser.parse(source, base_path: path_or_uri.to_s)
    end

    def merge_includes(doc, base)
      return doc if doc.nil?

      acc = Accumulators.new(
        doc.types.dup,
        doc.elements.dup,
        doc.groups.dup,
        doc.attribute_groups.dup
      )

      apply_includes(doc.includes, base, acc)
      apply_imports(doc.imports, base, acc)

      Schema::Document.new(
        target_namespace: doc.target_namespace,
        namespaces: doc.namespaces,
        types: acc.types,
        elements: acc.elements,
        groups: acc.groups,
        attribute_groups: acc.attribute_groups,
        imports: doc.imports.dup,
        includes: []
      )
    end

    def apply_includes(includes, base, acc)
      includes.each do |inc|
        inc_path = resolve(base, inc.schema_location)
        included = load_one(inc_path)
        next if included.nil?

        included = merge_includes(included, base_for(inc_path))
        acc.types.concat(included.types)
        acc.elements.concat(included.elements)
        acc.groups.concat(included.groups)
        acc.attribute_groups.concat(included.attribute_groups)
      end
    end

    def apply_imports(imports, base, acc)
      imports.each do |imp|
        next if imp.schema_location.nil? || imp.schema_location.empty?

        imp_path = resolve(base, imp.schema_location)
        imported = load_one(imp_path)
        next if imported.nil?

        imported = merge_includes(imported, base_for(imp_path))
        acc.types.concat(imported.types)
        acc.elements.concat(imported.elements)
        acc.groups.concat(imported.groups)
        acc.attribute_groups.concat(imported.attribute_groups)
      end
    end

    def read(path_or_uri)
      if remote?(path_or_uri)
        raise FetchError.new("remote fetch disabled for #{path_or_uri}", source: path_or_uri.to_s) unless @fetch_remote

        fetch_remote(path_or_uri)
      else
        File.read(path_or_uri)
      end
    end

    def fetch_remote(uri)
      uri = URI(uri)
      response = Net::HTTP.start(uri.hostname, uri.port, use_ssl: uri.scheme == "https", read_timeout: 30) do |http|
        http.get(uri.request_uri)
      end
      raise FetchError.new("HTTP #{response.code} for #{uri}", source: uri.to_s) unless response.is_a?(Net::HTTPSuccess)

      response.body
    end

    def remote?(loc)
      loc.to_s.match?(%r{\Ahttps?://})
    end

    def base_for(path_or_uri)
      remote?(path_or_uri) ? URI(path_or_uri) : File.dirname(File.expand_path(path_or_uri))
    end

    def resolve(base, location)
      return location if remote?(location)

      if base.is_a?(URI)
        URI.join(base.to_s, location).to_s
      else
        File.expand_path(location, base)
      end
    end

    def canonicalize(loc)
      remote?(loc) ? URI(loc).to_s : File.expand_path(loc)
    end
  end
end
