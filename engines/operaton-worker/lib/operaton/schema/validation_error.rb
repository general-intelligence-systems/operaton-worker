# frozen_string_literal: true

module Operaton
  module Schema
    # Raised when a Definition instance fails schema validation.
    #
    # Collects JSONSchemer error details and formats them as a
    # human-readable list with dot-notation field paths.
    #
    #   ExternalTaskDto validation failed:
    #     - workerId is required but missing
    #     - retries must be integer
    #
    class ValidationError < StandardError
      attr_reader :errors, :definition_name, :data

      def initialize(errors, definition_name:, data: nil)
        @errors          = errors
        @definition_name = definition_name
        @data            = data

        super(build_message)
      end

      private

        def build_message
          lines = errors.map { |e| "  - #{format_error(e)}" }
          "#{definition_name} validation failed:\n#{lines.join("\n")}"
        end

        def format_error(error)
          path  = format_path(error)
          type  = error["type"]

          case type
          when "required"
            missing = error.dig("details", "missing_keys")&.join(", ") || "unknown"
            if path.empty?
              "#{missing} is required but missing"
            else
              "#{path}.#{missing} is required but missing"
            end
          when "type"
            expected = Array(error.dig("schema", "type")).join(" or ")
            "#{path.empty? ? "(root)" : path} must be #{expected}"
          when "enum"
            allowed = error.dig("schema", "enum")&.join(", ") || "?"
            "#{path.empty? ? "(root)" : path} must be one of: #{allowed}"
          when "pattern"
            pattern = error.dig("schema", "pattern")
            "#{path.empty? ? "(root)" : path} must match pattern #{pattern}"
          when "format"
            fmt = error.dig("schema", "format")
            "#{path.empty? ? "(root)" : path} must be a valid #{fmt}"
          when "minimum", "maximum"
            "#{path.empty? ? "(root)" : path} #{error["error"]}"
          when "additionalProperties"
            "#{path.empty? ? "(root)" : path} has unknown properties"
          else
            detail = error["error"] || error["type"] || "invalid"
            "#{path.empty? ? "(root)" : path} #{detail}"
          end
        end

        # Convert JSON pointer like "/properties/capabilities/streaming"
        # to dot notation like "capabilities.streaming"
        def format_path(error)
          pointer = error["data_pointer"].to_s
          return "" if pointer.empty? || pointer == "/"

          pointer.delete_prefix("/").gsub("/", ".")
        end
    end
  end
end
