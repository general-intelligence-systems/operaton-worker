Partial("bpmn_js_rails/diagrams/_shared/menu")

Wrapper(id: "bpmn-app") {
  if @diagram.description.present?
    Wrapper(html_class: "bpmn-description", style: "padding: 0.5rem 1rem;") { text @diagram.description }
  end
  Wrapper(html_class: "bpmn-content") {
    BpmnJsViewer(@diagram)
  }
}
