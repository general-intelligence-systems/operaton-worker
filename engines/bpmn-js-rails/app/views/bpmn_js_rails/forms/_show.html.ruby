Partial("bpmn_js_rails/forms/_shared/menu")

Wrapper(id: "bpmn-app") {
  if @form.description.present?
    Wrapper(html_class: "bpmn-description", style: "padding: 0.5rem 1rem;") { text @form.description }
  end
  Wrapper(html_class: "bpmn-content") {
    FormJsViewer(@form)
  }
}
