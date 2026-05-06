list_layout = controller_name == "diagrams" && action_name == "index" && params[:layout_view] == "list"

href = if list_layout
  url_for(request.query_parameters.merge(process_id: diagram.id, layout_view: "list"))
else
  diagram_path(diagram)
end

LinkTo(href: href, data: { turbo_frame: "_top", action: "click->fui-item-list#select" }) {
  Wrapper(html_class: "note-card", data: { "fui-item-list-target": "item", item_id: diagram.id }) {
    Wrapper(html_class: "note-card-title") { text diagram.name }
    Wrapper(html_class: "note-card-meta") {
      Label(color: diagram.status == "published" ? :green : :grey, size: :mini) { text diagram.status }
    }
    Wrapper(html_class: "note-card-meta") {
      text diagram.updated_at&.strftime("%Y-%m-%d %H:%M")
    }
  }
}
