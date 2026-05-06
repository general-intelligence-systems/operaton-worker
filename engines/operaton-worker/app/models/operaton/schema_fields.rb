# frozen_string_literal: true

module Operaton
  # Converts an OpenAPI schema definition's properties into renderable
  # field descriptors for the view layer.
  #
  # Can be called with either a DTO name or a REST resource path.
  # When given a resource path, it looks up the request body schema
  # from the OpenAPI spec.
  #
  #   SchemaFields.call("ExternalTaskDto", data)
  #   SchemaFields.call("authorization", data)   # resolves via /authorization/create POST body
  #
  class SchemaFields
    # Create/update request body DTO for each REST resource.
    # Maps resource path -> DTO name from the OpenAPI spec.
    RESOURCE_DTOS = {
      "authorization"  => "AuthorizationCreateDto",
      "deployment"     => nil, # multipart, no JSON schema
      "filter"         => "CreateFilterDto",
      "group"          => "GroupDto",
      "task"           => "TaskDto",
      "tenant"         => "TenantDto",
      "user"           => "UserDto",
    }.freeze

    # Update DTOs (PUT /{resource}/{id}).
    UPDATE_DTOS = {
      "authorization" => "AuthorizationUpdateDto",
      "filter"        => "CreateFilterDto",
      "group"         => "GroupDto",
      "task"          => "TaskDto",
      "tenant"        => "TenantDto",
    }.freeze

    def self.call(resource_or_dto, data = {})
      new(resource_or_dto, data).call
    end

    def initialize(resource_or_dto, data)
      @resource_or_dto = resource_or_dto
      @data = data || {}
      @raw_schema = Schema.raw_schema
    end

    def call
      definition = resolve_definition
      return [] unless definition

      properties = resolve_all_properties(definition)
      required = resolve_all_required(definition)

      properties.map do |name, prop|
        build_field(name, prop, value_for(@data, name), "resource[#{name}]", required.include?(name))
      end
    end

    private

      def resolve_definition
        # First try as a direct DTO name
        if components_schemas.key?(@resource_or_dto)
          return components_schemas[@resource_or_dto]
        end

        # Then try as a resource name -> mapped DTO
        dto_name = RESOURCE_DTOS[@resource_or_dto]
        return nil unless dto_name
        components_schemas[dto_name]
      end

      def components_schemas
        @raw_schema.dig("components", "schemas") || {}
      end

      def value_for(data, name)
        data[name.to_sym] || data[name]
      end

      def resolve_all_properties(definition)
        properties = {}

        if definition.key?("allOf")
          definition["allOf"].each do |part|
            if part.key?("$ref")
              ref_name = part["$ref"].split("/").last
              referenced = components_schemas[ref_name]
              properties.merge!(resolve_all_properties(referenced)) if referenced
            else
              properties.merge!(part.fetch("properties", {}))
            end
          end
        end

        properties.merge!(definition.fetch("properties", {}))
        properties
      end

      def resolve_all_required(definition)
        required = Set.new(definition.fetch("required", []))

        if definition.key?("allOf")
          definition["allOf"].each do |part|
            if part.key?("$ref")
              ref_name = part["$ref"].split("/").last
              referenced = components_schemas[ref_name]
              required.merge(resolve_all_required(referenced)) if referenced
            else
              required.merge(part.fetch("required", []))
            end
          end
        end

        required
      end

      def build_field(name, prop_schema, value, path, required, depth: 0)
        prop_schema = resolve_ref(prop_schema)
        type = prop_schema["type"]
        enum_values = prop_schema["enum"]
        description = prop_schema["description"]
        format = prop_schema["format"]

        if enum_values
          choices = enum_values.map { |v| [v, v] }
          { method: :select, attr: name.to_sym, choices: choices,
            options: { selected: value.to_s, name: path, label: name, required: required, hint: description } }

        elsif type == "boolean"
          { method: :check_box, attr: name.to_sym,
            options: { checked: !!value, name: path, label: name, kind: :toggle, hint: description } }

        elsif type == "integer" || type == "number" || format&.start_with?("int")
          { method: :number_field, attr: name.to_sym,
            options: { value: value, name: path, label: name, required: required, hint: description } }

        elsif type == "string" && format == "date-time"
          { method: :datetime_local_field, attr: name.to_sym,
            options: { value: value, name: path, label: name, required: required, hint: description } }

        elsif type == "string"
          { method: :text_field, attr: name.to_sym,
            options: { value: value.to_s, name: path, label: name, required: required, hint: description } }

        elsif type == "array"
          build_array_field(name, prop_schema, value, path, required, description, depth)

        elsif type == "object" && prop_schema["additionalProperties"]
          { type: :map, attr: name.to_sym, label: name, hint: description, path: path,
            values: (value.is_a?(Hash) ? value.to_a : []) }

        elsif type == "object" || prop_schema["properties"]
          build_object_field(name, prop_schema, value, path, required, description, depth)

        else
          { method: :text_field, attr: name.to_sym,
            options: { value: value.to_s, name: path, label: name, required: required, hint: description } }
        end
      end

      def build_object_field(name, prop_schema, value, path, required, description, depth)
        props = prop_schema["properties"] || {}
        req = Set.new(prop_schema["required"] || [])
        value = value || {}
        {
          type: :object, attr: name.to_sym, label: name, hint: description, open: depth < 1,
          fields: props.map do |pname, ps|
            build_field(pname, ps, value_for(value, pname), "#{path}[#{pname}]", req.include?(pname), depth: depth + 1)
          end
        }
      end

      def build_array_field(name, prop_schema, value, path, required, description, depth)
        items_schema = resolve_ref(prop_schema["items"] || {})
        items_type = items_schema["type"]
        {
          type: :array, attr: name.to_sym, label: name, required: required, hint: description,
          path: path, items_type: items_type, items_schema: items_schema, values: Array(value)
        }
      end

      def resolve_ref(prop_schema)
        if prop_schema["$ref"]
          ref_path = prop_schema["$ref"]
          parts = ref_path.split("/")
          if parts[1] == "components" && parts[2] == "schemas"
            components_schemas[parts[3]] || prop_schema
          else
            prop_schema
          end
        else
          prop_schema
        end
      end
  end
end
