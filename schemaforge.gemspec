# frozen_string_literal: true

require_relative "lib/schema_forge/version"

Gem::Specification.new do |spec|
  spec.name          = "schemaforge"
  spec.version       = SchemaForge::VERSION
  spec.authors       = ["igbanam"]
  spec.email         = ["xigbanam@gmail.com"]

  spec.summary       = "Generate Ruby Data.define value objects from XSD schemas."
  spec.description   = "Parses XSD files and emits Ruby Data.define value objects with runtime validation."
  spec.license       = "MIT"
  spec.required_ruby_version = ">= 3.2.0"

  spec.metadata["rubygems_mfa_required"] = "true"

  spec.files         = Dir["lib/**/*.rb", "exe/*", "README.md", "LICENSE.txt"]
  spec.bindir        = "exe"
  spec.executables   = ["schemaforge"]
  spec.require_paths = ["lib"]

  spec.add_dependency "nokogiri", "~> 1.16"
end
