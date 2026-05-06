Partial("bpmn_js_rails/element_templates/_shared/menu")

Wrapper(id: "bpmn-app") {
  if @element_template.description.present?
    Wrapper(html_class: "bpmn-description", style: "padding: 0.5rem 1rem;") { text @element_template.description }
  end

  Wrapper(style: "padding: 1rem;") {
    Table(celled: true, definition: true) {
      TableRow {
        TableCell(heading: true) { text "Template ID" }
        TableCell { text @element_template.template_id }
      }
      TableRow {
        TableCell(heading: true) { text "Applies To" }
        TableCell { text Array(@element_template.schema["appliesTo"]).join(", ") }
      }
      TableRow {
        TableCell(heading: true) { text "Properties" }
        TableCell { text "#{Array(@element_template.schema["properties"]).size} properties" }
      }
      TableRow {
        TableCell(heading: true) { text "Created" }
        TableCell { text @element_template.created_at&.strftime("%Y-%m-%d %H:%M") }
      }
      TableRow {
        TableCell(heading: true) { text "Updated" }
        TableCell { text @element_template.updated_at&.strftime("%Y-%m-%d %H:%M") }
      }
    }

    Header(size: :h4) { text "Schema" }
    Wrapper(style: "background: #f8f8f8; padding: 1rem; border-radius: 4px; overflow-x: auto;") {
      tag.pre(style: "margin: 0; font-size: 13px;") {
        text JSON.pretty_generate(@element_template.schema)
      }
    }
  }
}
