Form(
  model: form_submission,
  url: form_submission.persisted? ? form_form_submission_path(@form, form_submission) : form_form_submissions_path(@form),
  class: "ui form bpmn-form"
) {
  if form_submission.errors.any?
    Message(type: :error) { |c|
      c.header { text pluralize(form_submission.errors.count, "error") + " prohibited this submission from being saved" }
      form_submission.errors.full_messages.each { |msg| Paragraph { text msg } }
    }
  end

  Menu(attached: "top") {
    BackButton(href: form_form_submissions_path(@form), icon: "arrow left")

    MenuItem(header: true) {
      text form_submission.persisted? ? "Edit Submission ##{form_submission.id}" : "New Submission"
    }

    SubMenu(position: "right") {
      MenuItem {
        Label(size: :small) { text "v#{form_version.version_number}" }
      }
      MenuItem {
        Button(variant: :primary, type: :submit, icon: "save", size: :small) {
          text form_submission.persisted? ? "Update" : "Save Draft"
        }
      }
    }
  }

  Wrapper(html_class: "bpmn-content", data: {
    controller: "form-submission",
    action: "form-js-viewer:changed->form-submission#dataChanged form-js-viewer:submit->form-submission#dataChanged"
  }) {
    FormJsViewer(form_version, data: form_submission.data || {})
    tag.input(
      type: "hidden",
      name: "form_submission[data]",
      value: (form_submission.data || {}).to_json,
      data: { form_submission_target: "dataField" }
    )
  }
}
