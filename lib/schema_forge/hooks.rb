# frozen_string_literal: true

module SchemaForge
  module Hooks
    class Base
      def on_complex_type(_node, _schema)
        true
      end

      def on_simple_type(_node, _schema)
        true
      end

      def on_element(_node, _schema)
        true
      end

      def on_attribute(_node, _schema)
        true
      end

      def on_annotation(_node, _schema)
        true
      end

      def on_generate(_type, _generator)
        true
      end

      def on_emit_source(source)
        source
      end
    end
  end
end
