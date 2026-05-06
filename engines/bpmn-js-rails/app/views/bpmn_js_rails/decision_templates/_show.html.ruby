Partial("bpmn_js_rails/decision_templates/_shared/menu")

Wrapper(id: "bpmn-app") {
  if @decision_template.description.present?
    Wrapper(html_class: "bpmn-description", style: "padding: 0.5rem 1rem;") { text @decision_template.description }
  end
  Wrapper(html_class: "bpmn-content") {
    DmnJsViewer(@decision_template)
  }
}
