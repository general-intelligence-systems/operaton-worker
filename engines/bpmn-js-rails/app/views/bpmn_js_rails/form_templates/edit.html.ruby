content_for(:head) { form_js_assets(:editor) }

Wrapper(id: "bpmn-app") {
  Partial("form", form_template: @form_template)
}
