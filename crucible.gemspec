# frozen_string_literal: true

require_relative "lib/crucible/version"

Gem::Specification.new do |spec|
  spec.name          = "crucible"
  spec.version       = Crucible::VERSION
  spec.authors       = ["TODO"]
  spec.email         = ["TODO@example.com"]

  spec.summary       = "Generate Ruby Data.define value objects from XSD schemas."
  spec.description   = "Crucible parses XSD files and emits Ruby Data.define value objects with as much runtime validation as the XSD permits."
  spec.license       = "MIT"
  spec.required_ruby_version = ">= 3.2.0"

  spec.files         = Dir["lib/**/*.rb", "exe/*", "README.md", "LICENSE.txt"]
  spec.bindir        = "exe"
  spec.executables   = ["crucible"]
  spec.require_paths = ["lib"]

  spec.add_dependency "nokogiri", "~> 1.16"

  spec.add_development_dependency "minitest", "~> 5.20"
  spec.add_development_dependency "rake", "~> 13.0"
  spec.add_development_dependency "rubocop", "~> 1.60"
  spec.add_development_dependency "webmock", "~> 3.20"
end
