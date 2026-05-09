# frozen_string_literal: true

require_relative "lib/crucible/version"

Gem::Specification.new do |spec|
  spec.name          = "crucible"
  spec.version       = Crucible::VERSION
  spec.authors       = ["TODO"]
  spec.email         = ["TODO@example.com"]

  spec.summary       = "Generate Ruby Data.define value objects from XSD schemas."
  spec.description   = "Parses XSD files and emits Ruby Data.define value objects with runtime validation."
  spec.license       = "MIT"
  spec.required_ruby_version = ">= 3.2.0"

  spec.metadata["rubygems_mfa_required"] = "true"

  spec.files         = Dir["lib/**/*.rb", "exe/*", "README.md", "LICENSE.txt"]
  spec.bindir        = "exe"
  spec.executables   = ["crucible"]
  spec.require_paths = ["lib"]

  spec.add_dependency "nokogiri", "~> 1.16"
end
