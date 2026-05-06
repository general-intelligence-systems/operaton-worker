# frozen_string_literal: true

module BpmnJsRails
  class ElementTemplate < ActiveRecord::Base
    self.table_name = "bpmn_js_rails_element_templates"

    validates :name, presence: true
    validates :template_id, presence: true, uniqueness: true
    validates :schema, presence: true
    validate :schema_has_required_keys

    attribute :schema, :json, default: -> {
      {
        "$schema" => "https://unpkg.com/@camunda/element-templates-json-schema/resources/schema.json",
        "name" => "",
        "id" => "",
        "appliesTo" => ["bpmn:ServiceTask"],
        "properties" => []
      }
    }

    def self.all_templates_json
      pluck(:schema)
    end

    def display_name
      name
    end

    def self.ransackable_attributes(auth_object = nil)
      %w[id name template_id description created_at updated_at]
    end

    def self.ransackable_associations(auth_object = nil)
      []
    end

    private

    def schema_has_required_keys
      return unless schema.present?

      %w[id name appliesTo properties].each do |key|
        errors.add(:schema, "must contain '#{key}' key") unless schema.key?(key)
      end
    end
  end
end
