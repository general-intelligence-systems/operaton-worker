# frozen_string_literal: true

module BpmnJsRails
  class Form < ActiveRecord::Base
    self.table_name = "bpmn_js_rails_forms"

    STATUSES = %w[draft published].freeze

    belongs_to :form_template, class_name: "BpmnJsRails::FormTemplate",
               foreign_key: :form_template_id, optional: true

    has_many :form_versions, class_name: "BpmnJsRails::FormVersion",
             foreign_key: :form_id, dependent: :destroy
    has_many :form_submissions, through: :form_versions

    validates :name, presence: true
    validates :schema, presence: true
    validates :status, inclusion: { in: STATUSES }

    scope :draft, -> { where(status: "draft") }
    scope :published, -> { where(status: "published") }
    scope :alive, -> { where(deleted_at: nil) }
    scope :deleted, -> { where.not(deleted_at: nil) }

    attribute :schema, :json, default: -> { { "type" => "default", "components" => [] } }
    attribute :status, :string, default: "draft"

    def published?
      status == "published"
    end

    def draft?
      status == "draft"
    end

    # Publishes the form and creates a new FormVersion snapshot.
    # Always creates a new version (even if schema unchanged).
    def publish!
      transaction do
        next_number = (form_versions.maximum(:version_number) || 0) + 1

        form_versions.create!(
          version_number: next_number,
          schema: schema
        )

        update!(status: "published")
      end
    end

    # Returns the latest published FormVersion.
    def current_version
      form_versions.order(version_number: :desc).first
    end

    # Returns the current version number, or 0 if never published.
    def current_version_number
      current_version&.version_number || 0
    end

    # Soft-delete: sets deleted_at instead of destroying the record.
    def soft_delete!
      update!(deleted_at: Time.current)
    end

    def deleted?
      deleted_at.present?
    end

    def display_name
      name
    end

    def self.ransackable_attributes(auth_object = nil)
      %w[id name description status created_at updated_at deleted_at]
    end

    def self.ransackable_associations(auth_object = nil)
      %w[form_template form_versions form_submissions]
    end
  end
end
