# SchemaForge

Generate Ruby `Data.define` value objects from XSD (XML Schema) files.

## Status

Released. The design is documented in the repository.

## Usage

```ruby
require "schema_forge"

SchemaForge.generate(
  input: "schemas/",
  output: "lib/generated",
  module_name: "Schema",
)
```

CLI:

```sh
schema_forge schemas/ --out lib/generated --module Schema
```
