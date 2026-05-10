# frozen_string_literal: true

require_relative "crucible/version"
require_relative "crucible/errors"
require_relative "crucible/builtin_types"
require_relative "crucible/schema"
require_relative "crucible/parser"
require_relative "crucible/loader"
require_relative "crucible/resolver"
require_relative "crucible/naming"
require_relative "crucible/hooks"
require_relative "crucible/generator"
require_relative "crucible/writer"

module Crucible
  module_function

  def generate(input:, output:, module_name: "Schema", hooks: nil, fetch_remote: true)
    each_xsd(input) do |path|
      source = generate_one(path, module_name: module_name, hooks: hooks, fetch_remote: fetch_remote)
      Writer.write(output, path, source)
    end
  end

  def generate_string(input:, module_name: "Schema", hooks: nil, fetch_remote: true)
    paths = enumerate_xsd(input)
    raise ArgumentError, "generate_string requires a single XSD file, got: #{input}" if paths.size != 1

    generate_one(paths.first, module_name: module_name, hooks: hooks, fetch_remote: fetch_remote)
  end

  def each_xsd(input, &)
    enumerate_xsd(input).each(&)
  end

  def enumerate_xsd(input)
    if File.directory?(input)
      Dir[File.join(input, "*.xsd")]
    else
      [input]
    end
  end

  def generate_one(path, module_name:, hooks:, fetch_remote:)
    doc = Loader.load(path, fetch_remote: fetch_remote)
    resolved = Resolver.resolve(doc)
    Generator.new(module_name: module_name, hooks: hooks).emit(resolved)
  end
end
