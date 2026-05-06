# frozen_string_literal: true

module Operaton
  module Schema
    # Base class for schema-validated Operaton REST API objects.
    #
    # Each DTO type (ExternalTaskDto, ProcessDefinitionDto, etc.)
    # gets a dynamically-generated subclass of Definition with:
    #   - A JSONSchemer sub-schema attached (.schema)
    #   - Reader methods for each property (snake_case)
    #   - Validation via .valid? / .valid!
    #
    #   task = Operaton::Schema["ExternalTaskDto"].new(
    #     worker_id: "w1",
    #     topic_name: "invoices"
    #   )
    #   task.valid?      #=> true
    #   task.worker_id   #=> "w1"
    #   task.topic_name  #=> "invoices"
    #   task.to_h        #=> { "workerId" => "w1", "topicName" => "invoices" }
    #
    class Definition

      def initialize(hash = {})
        props    = self.class.schema_properties
        snake    = self.class.snake_to_camel_map
        @data    = {}

        hash.each do |key, value|
          k = key.to_s

          # Resolve snake_case input to camelCase storage key
          camel = snake[k] || k

          if props.include?(camel)
            @data[camel] = value.is_a?(Definition) ? value.to_h : value
          end
        end
      end

      # --- class methods overridden by the factory -----------------------

      def self.schema
        raise "Operaton::Schema::Definition should NOT be instantiated directly"
      end

      def self.definition_name
        raise "Operaton::Schema::Definition should NOT be instantiated directly"
      end

      def self.schema_properties
        raise "Operaton::Schema::Definition should NOT be instantiated directly"
      end

      def self.snake_to_camel_map
        raise "Operaton::Schema::Definition should NOT be instantiated directly"
      end

      # --- validation ----------------------------------------------------

      def valid?
        self.class.schema.valid?(to_h)
      end

      def valid!
        errors = self.class.schema.validate(to_h).to_a
        return true if errors.empty?

        raise ValidationError.new(errors,
          definition_name: self.class.definition_name,
          data: to_h
        )
      end

      # --- serialization -------------------------------------------------

      # Returns the data as a plain Hash with camelCase string keys,
      # matching the JSON wire format.
      def to_h
        deep_compact(@data)
      end

      def ==(other)
        other.is_a?(Definition) && to_h == other.to_h
      end

      def inspect
        "#<#{self.class.definition_name} #{to_h.inspect}>"
      end

      private

        def deep_compact(obj)
          case obj
          when Hash
            obj.each_with_object({}) do |(k, v), result|
              compacted = deep_compact(v)
              result[k] = compacted unless compacted.nil?
            end
          when Array
            obj.map { |v| deep_compact(v) }
          when Definition
            obj.to_h
          else
            obj
          end
        end
    end
  end
end
