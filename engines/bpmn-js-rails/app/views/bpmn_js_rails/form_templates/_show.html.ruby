Partial("bpmn_js_rails/form_templates/_shared/menu")

Wrapper(id: "bpmn-app") {
  if @form_template.description.present?
    Wrapper(html_class: "bpmn-description", style: "padding: 0.5rem 1rem;") { text @form_template.description }
  end
  Wrapper(html_class: "bpmn-content") {
    FormJsViewer(@form_template)
  }
}
