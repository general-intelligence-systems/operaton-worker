# frozen_string_literal: true

require "json"
require "json_schemer"
require "operaton/schema/definition"
require "operaton/schema/validation_error"

module Operaton
  # Schema-validated Operaton REST API objects, powered by json_schemer.
  #
  # Loads the bundled OpenAPI 3.0.2 schema from data/operaton-rest-api.json,
  # and dynamically generates Definition subclasses for each DTO.
  #
  #   Operaton::Schema["ExternalTaskDto"]
  #   #=> Class < Definition with .schema, .valid?, reader methods
  #
  #   Operaton::Schema["ProcessDefinitionDto"]
  #   #=> Class < Definition
  #
  #   Operaton::Schema.list_definitions
  #   #=> ["AbstractSetRemovalTimeDto", "ActivityInstanceDto", ...]
  #
  module Schema
    DATA_PATH = File.expand_path("../../data/operaton-rest-api.json", __dir__).freeze

    @definition_classes = {}
    @schemer = nil
    @raw_schema = nil

    class << self
      # Look up a definition by name.
      #
      #   Operaton::Schema["ExternalTaskDto"]
      #   #=> Class < Definition
      #
      def [](name)
        @definition_classes[name] ||= begin
          schemas = components_schemas

          unless schemas.key?(name)
            raise "No Operaton schema found for #{name.inspect}!" \
              "\nAvailable: #{list_definitions.join(", ")}"
          end

          ref_schema = schemer.ref("#/components/schemas/#{name}")
          properties = resolve_properties(schemas[name])
          build_definition_class(ref_schema, name, properties)
        end
      end

      # All available DTO names, sorted.
      #
      #   Operaton::Schema.list_definitions
      #   #=> ["AbstractSetRemovalTimeDto", "ActivityInstanceDto", ...]
      #
      def list_definitions
        components_schemas.keys.sort
      end

      # The JSONSchemer instance for the full OpenAPI schema.
      def schemer
        @schemer ||= JSONSchemer.openapi(raw_schema)
      end

      # The parsed JSON schema hash.
      def raw_schema
        @raw_schema ||= JSON.parse(File.read(DATA_PATH))
      end

      # Reset all cached state (useful for tests).
      def reset!
        @definition_classes.clear
        @schemer = nil
        @raw_schema = nil
      end

      private

        def components_schemas
          raw_schema.dig("components", "schemas") || {}
        end

        # Recursively resolve all properties from a schema definition,
        # walking through allOf to collect inherited properties.
        def resolve_properties(definition)
          properties = {}

          if definition.key?("allOf")
            definition["allOf"].each do |part|
              if part.key?("$ref")
                ref_name = part["$ref"].split("/").last
                referenced = components_schemas[ref_name]
                properties.merge!(resolve_properties(referenced)) if referenced
              else
                properties.merge!(part.fetch("properties", {}))
              end
            end
          end

          properties.merge!(definition.fetch("properties", {}))
          properties
        end

        # Build a Definition subclass for a specific Operaton DTO.
        def build_definition_class(schema_instance, definition_name, properties)
          camel_keys     = properties.keys
          snake_to_camel = build_snake_to_camel(camel_keys)

          reader_pairs = camel_keys.map { |ck| [camel_to_snake(ck).to_sym, ck] }

          Class.new(Definition) do
            @schema            = schema_instance
            @definition_name   = definition_name
            @schema_properties = camel_keys
            @snake_to_camel    = snake_to_camel

            class << self
              def schema           = @schema
              def definition_name  = @definition_name
              def schema_properties = @schema_properties
              def snake_to_camel_map = @snake_to_camel
            end

            reader_pairs.each do |snake_sym, camel_key|
              define_method(snake_sym) { @data[camel_key] }
            end
          end
        end

        def build_snake_to_camel(camel_keys)
          map = {}
          camel_keys.each do |camel|
            snake = camel_to_snake(camel)
            map[snake] = camel
            map[camel] = camel
          end
          map
        end

        def camel_to_snake(str)
          str.gsub(/([A-Z])/) { "_#{$1.downcase}" }
             .delete_prefix("_")
        end
    end
  end
end
