# frozen_string_literal: true

module BpmnJsRails
  class DecisionTemplate < ActiveRecord::Base
    self.table_name = "bpmn_js_rails_decision_templates"

    has_many :decisions, class_name: "BpmnJsRails::Decision",
             foreign_key: :decision_template_id, dependent: :nullify

    validates :name, presence: true
    validates :xml, presence: true

    attribute :xml, :string, default: -> { BpmnJsRails::Decision::DEFAULT_XML }

    # Creates a new Decision pre-filled with this template's XML.
    def create_decision!(attrs = {})
      decisions.create!(
        { name: attrs.delete(:name) || "#{name} (copy)", xml: xml, description: description }.merge(attrs)
      )
    end

    def display_name
      name
    end

    def self.ransackable_attributes(auth_object = nil)
      %w[id name description created_at updated_at]
    end

    def self.ransackable_associations(auth_object = nil)
      %w[decisions]
    end
  end
end
