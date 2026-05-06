content_for(:head) { form_js_assets(:viewer) }

Menu(attached: "top") {
  BackButton(href: form_form_submissions_path(@form), icon: "arrow left")

  MenuItem(header: true) {
    text "Submission ##{@form_submission.id}"
  }

  SubMenu(position: "right") {
    MenuItem {
      Label(color: @form_submission.submitted? ? :green : :yellow, size: :small) {
        text @form_submission.status
      }
    }
    MenuItem {
      Label(size: :small) { text "v#{@form_submission.form_version.version_number}" }
    }
    if @form_submission.draft?
      MenuItem(href: edit_form_form_submission_path(@form, @form_submission), icon: "edit") { text "Edit" }
      MenuItem {
        Form(model: @form_submission, url: submit_form_form_submission_path(@form, @form_submission), method: :post, style: "display: inline;") {
          Button(variant: :primary, type: :submit, icon: "check", size: :small) { text "Submit" }
        }
      }
    end
  }
}

Wrapper(id: "bpmn-app") {
  if @form_submission.submitted_at.present?
    Wrapper(html_class: "bpmn-description", style: "padding: 0.5rem 1rem;") {
      text "Submitted #{time_ago_in_words(@form_submission.submitted_at)} ago"
    }
  end
  Wrapper(html_class: "bpmn-content") {
    FormJsViewer(@form_submission.form_version, data: @form_submission.data)
  }
}
