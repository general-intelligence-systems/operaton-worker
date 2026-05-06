content_for(:head) { form_js_assets(:viewer) }

Wrapper(id: "bpmn-app") {
  Partial("form", form_submission: @form_submission, form_version: @form_version)
}
