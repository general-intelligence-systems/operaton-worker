Partial("bpmn_js_rails/process_templates/_shared/menu")

Wrapper(id: "bpmn-app") {
  if @process_template.description.present?
    Wrapper(html_class: "bpmn-description", style: "padding: 0.5rem 1rem;") { text @process_template.description }
  end
  Wrapper(html_class: "bpmn-content") {
    BpmnJsViewer(@process_template)
  }
}
