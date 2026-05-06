# frozen_string_literal: true

module BpmnJsRails
  class FormSubmission < ActiveRecord::Base
    self.table_name = "bpmn_js_rails_form_submissions"

    STATUSES = %w[draft submitted].freeze

    belongs_to :form_version, class_name: "BpmnJsRails::FormVersion"
    has_one :form, through: :form_version

    validates :data, presence: true
    validates :status, inclusion: { in: STATUSES }

    scope :draft, -> { where(status: "draft") }
    scope :submitted, -> { where(status: "submitted") }

    attribute :data, :json, default: -> { {} }
    attribute :status, :string, default: "draft"

    def draft?
      status == "draft"
    end

    def submitted?
      status == "submitted"
    end

    # Finalizes the submission — marks it as submitted and records the timestamp.
    def submit!
      update!(status: "submitted", submitted_at: Time.current)
    end

    # Convenience: the form schema this submission was filled against.
    def form_schema
      form_version.schema
    end

    def self.ransackable_attributes(auth_object = nil)
      %w[id form_version_id status submitted_at created_at updated_at]
    end

    def self.ransackable_associations(auth_object = nil)
      %w[form_version form]
    end
  end
end
