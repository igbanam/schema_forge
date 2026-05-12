# frozen_string_literal: true

module SchemaForge
  module Schema
    Document = Data.define(
      :target_namespace, :namespaces, :types, :elements,
      :groups, :attribute_groups, :imports, :includes
    )

    ComplexType = Data.define(
      :name, :anonymous, :base, :derivation,
      :attributes, :attribute_groups, :content, :mixed, :doc
    )

    SimpleType = Data.define(:name, :anonymous, :body, :doc)

    Element = Data.define(
      :name, :type_ref, :inline_type,
      :min_occurs, :max_occurs, :nillable, :default, :fixed, :doc
    )

    Attribute = Data.define(
      :name, :type_ref, :inline_type, :use, :default, :fixed, :doc
    )

    Sequence = Data.define(:items, :min_occurs, :max_occurs)
    Choice   = Data.define(:items, :min_occurs, :max_occurs)

    Group             = Data.define(:name, :content)
    GroupRef          = Data.define(:ref, :min_occurs, :max_occurs)
    AttributeGroup    = Data.define(:name, :attributes, :attribute_groups)
    AttributeGroupRef = Data.define(:ref)

    Restriction = Data.define(:base, :facets)
    Extension   = Data.define(:base, :content, :attributes, :attribute_groups)

    List  = Data.define(:item_type)
    Union = Data.define(:member_types)

    TypeRef = Data.define(:namespace, :local_name)

    Any = Data.define(:namespace, :process_contents, :min_occurs, :max_occurs)

    Import  = Data.define(:namespace, :schema_location)
    Include = Data.define(:schema_location)
  end
end
