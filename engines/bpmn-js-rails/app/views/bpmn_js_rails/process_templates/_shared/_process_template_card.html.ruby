list_layout = controller_name == "process_templates" && action_name == "index" && params[:layout_view] == "list"

href = if list_layout
  url_for(request.query_parameters.merge(process_template_id: process_template.id, layout_view: "list"))
else
  process_template_path(process_template)
end

LinkTo(href: href, data: { turbo_frame: "_top", action: "click->fui-item-list#select" }) {
  Wrapper(html_class: "note-card", data: { "fui-item-list-target": "item", item_id: process_template.id }) {
    Wrapper(html_class: "note-card-title") { text process_template.name }
    Wrapper(html_class: "note-card-meta") {
      Label(color: :blue, size: :mini) { text "template" }
    }
    Wrapper(html_class: "note-card-meta") {
      text process_template.updated_at&.strftime("%Y-%m-%d %H:%M")
    }
  }
}
