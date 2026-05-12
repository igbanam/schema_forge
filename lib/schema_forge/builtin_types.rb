# frozen_string_literal: true

module SchemaForge
  module BuiltinTypes
    XSD_NAMESPACE = "http://www.w3.org/2001/XMLSchema"

    STRING_TYPES = %w[
      string anyURI QName NOTATION normalizedString token language
      Name NCName ID IDREF IDREFS ENTITY ENTITIES NMTOKEN NMTOKENS
      base64Binary hexBinary
      date dateTime time duration gDay gMonth gMonthDay gYear gYearMonth
    ].freeze

    INTEGER_TYPES = %w[
      byte short int long integer negativeInteger nonNegativeInteger
      nonPositiveInteger positiveInteger
      unsignedByte unsignedShort unsignedInt unsignedLong
    ].freeze

    FLOAT_TYPES = %w[decimal float double].freeze

    BOOLEAN_TYPES = %w[boolean].freeze

    MAPPING = STRING_TYPES.to_h { |t| [t, "String"] }.merge(
      INTEGER_TYPES.to_h { |t| [t, "Integer"] }
    ).merge(
      FLOAT_TYPES.to_h   { |t| [t, "Float"] }
    ).merge(
      BOOLEAN_TYPES.to_h { |t| [t, "Object"] }
    ).freeze

    module_function

    def ruby_type_for(namespace, local_name)
      return nil unless namespace == XSD_NAMESPACE

      MAPPING[local_name]
    end

    def builtin?(namespace, local_name)
      !ruby_type_for(namespace, local_name).nil?
    end
  end
end
