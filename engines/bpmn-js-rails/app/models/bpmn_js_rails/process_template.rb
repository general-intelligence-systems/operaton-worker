# frozen_string_literal: true

module BpmnJsRails
  class ProcessTemplate < ActiveRecord::Base
    self.table_name = "bpmn_js_rails_process_templates"

    has_many :processes, class_name: "BpmnJsRails::Process",
             foreign_key: :process_template_id, dependent: :nullify

    validates :name, presence: true
    validates :xml, presence: true

    attribute :xml, :string, default: -> { BpmnJsRails::Process::DEFAULT_XML }

    # Creates a new Process pre-filled with this template's XML.
    def create_process!(attrs = {})
      processes.create!(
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
      %w[processes]
    end
  end
end
