# frozen_string_literal: true

module BpmnJsRails
  class FormVersion < ActiveRecord::Base
    self.table_name = "bpmn_js_rails_form_versions"

    belongs_to :form, class_name: "BpmnJsRails::Form"
    has_many :form_submissions, class_name: "BpmnJsRails::FormSubmission",
             foreign_key: :form_version_id, dependent: :restrict_with_error

    validates :version_number, presence: true,
              numericality: { only_integer: true, greater_than: 0 },
              uniqueness: { scope: :form_id }
    validates :schema, presence: true

    # A version is considered locked (immutable) if any submissions reference it.
    def locked?
      form_submissions.exists?
    end

    def display_name
      "#{form.name} v#{version_number}"
    end

    # Prevent modification of locked versions.
    before_update :prevent_locked_update

    def self.ransackable_attributes(auth_object = nil)
      %w[id form_id version_number created_at updated_at]
    end

    def self.ransackable_associations(auth_object = nil)
      %w[form form_submissions]
    end

    private

    def prevent_locked_update
      if locked?
        errors.add(:base, "cannot modify a version that has submissions")
        throw(:abort)
      end
    end
  end
end
