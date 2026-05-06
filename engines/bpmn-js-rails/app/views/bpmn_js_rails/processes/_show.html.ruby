Partial("bpmn_js_rails/processes/_shared/menu")

Wrapper(id: "bpmn-app") {
  if @process.description.present?
    Wrapper(html_class: "bpmn-description", style: "padding: 0.5rem 1rem;") { text @process.description }
  end
  Wrapper(html_class: "bpmn-content") {
    BpmnJsViewer(@process)
  }
}
