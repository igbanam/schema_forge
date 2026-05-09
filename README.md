# Crucible

Generate Ruby `Data.define` value objects from XSD (XML Schema) files.

## Status

Pre-release. See `docs/superpowers/specs/2026-05-09-crucible-xsd-ruby-gem-design.md` for the design.

## Usage

```ruby
require "crucible"

Crucible.generate(
  input: "schemas/",
  output: "lib/generated",
  module_name: "Schema",
)
```

CLI:

```sh
crucible schemas/ --out lib/generated --module Schema
```
