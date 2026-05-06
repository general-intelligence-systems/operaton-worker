list_layout = controller_name == "element_templates" && action_name == "index" && params[:layout_view] == "list"

href = if list_layout
  url_for(request.query_parameters.merge(element_template_id: element_template.id, layout_view: "list"))
else
  element_template_path(element_template)
end

LinkTo(href: href, data: { turbo_frame: "_top", action: "click->fui-item-list#select" }) {
  Wrapper(html_class: "note-card", data: { "fui-item-list-target": "item", item_id: element_template.id }) {
    Wrapper(html_class: "note-card-title") { text element_template.name }
    Wrapper(html_class: "note-card-meta") {
      Label(color: :teal, size: :mini) { text element_template.template_id }
    }
    Wrapper(html_class: "note-card-meta") {
      text element_template.updated_at&.strftime("%Y-%m-%d %H:%M")
    }
  }
}
