list_layout = controller_name == "decisions" && action_name == "index" && params[:layout_view] == "list"

href = if list_layout
  url_for(request.query_parameters.merge(decision_id: decision.id, layout_view: "list"))
else
  decision_path(decision)
end

LinkTo(href: href, data: { turbo_frame: "_top", action: "click->fui-item-list#select" }) {
  Wrapper(html_class: "note-card", data: { "fui-item-list-target": "item", item_id: decision.id }) {
    Wrapper(html_class: "note-card-title") { text decision.name }
    Wrapper(html_class: "note-card-meta") {
      Label(color: decision.status == "published" ? :green : :grey, size: :mini) { text decision.status }
    }
    Wrapper(html_class: "note-card-meta") {
      text decision.updated_at&.strftime("%Y-%m-%d %H:%M")
    }
  }
}
