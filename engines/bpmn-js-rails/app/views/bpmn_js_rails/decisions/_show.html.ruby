Partial("bpmn_js_rails/decisions/_shared/menu")

Wrapper(id: "bpmn-app") {
  if @decision.description.present?
    Wrapper(html_class: "bpmn-description", style: "padding: 0.5rem 1rem;") { text @decision.description }
  end
  Wrapper(html_class: "bpmn-content") {
    DmnJsViewer(@decision)
  }
}
