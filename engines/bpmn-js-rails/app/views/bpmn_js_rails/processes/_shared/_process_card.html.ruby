list_layout = controller_name == "processes" && action_name == "index" && params[:layout_view] == "list"

href = if list_layout
  url_for(request.query_parameters.merge(process_id: process.id, layout_view: "list"))
else
  process_path(process)
end

LinkTo(href: href, data: { turbo_frame: "_top", action: "click->fui-item-list#select" }) {
  Wrapper(html_class: "note-card", data: { "fui-item-list-target": "item", item_id: process.id }) {
    Wrapper(html_class: "note-card-title") { text process.name }
    Wrapper(html_class: "note-card-meta") {
      Label(color: process.status == "published" ? :green : :grey, size: :mini) { text process.status }
    }
    Wrapper(html_class: "note-card-meta") {
      text process.updated_at&.strftime("%Y-%m-%d %H:%M")
    }
  }
}
