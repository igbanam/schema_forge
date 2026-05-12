# frozen_string_literal: true

module SchemaForge
  class Error < StandardError
    attr_reader :source

    def initialize(message = nil, source: nil)
      super(message)
      @source = source
    end
  end

  class ParseError    < Error; end
  class ResolveError  < Error; end
  class FetchError    < Error; end
  class GenerateError < Error; end
end
