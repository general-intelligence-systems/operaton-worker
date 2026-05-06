# frozen_string_literal: true

module BpmnJsRails
  class FormTemplate < ActiveRecord::Base
    self.table_name = "bpmn_js_rails_form_templates"

    has_many :forms, class_name: "BpmnJsRails::Form",
             foreign_key: :form_template_id, dependent: :nullify

    validates :name, presence: true
    validates :schema, presence: true

    attribute :schema, :json, default: -> { { "type" => "default", "components" => [] } }

    # Creates a new Form pre-filled with this template's schema.
    def create_form!(attrs = {})
      forms.create!(
        { name: attrs.delete(:name) || "#{name} (copy)", schema: schema, description: description }.merge(attrs)
      )
    end

    def display_name
      name
    end

    def self.ransackable_attributes(auth_object = nil)
      %w[id name description created_at updated_at]
    end

    def self.ransackable_associations(auth_object = nil)
      %w[forms]
    end
  end
end
