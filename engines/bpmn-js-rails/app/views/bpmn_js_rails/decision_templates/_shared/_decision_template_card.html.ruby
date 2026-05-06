list_layout = controller_name == "decision_templates" && action_name == "index" && params[:layout_view] == "list"

href = if list_layout
  url_for(request.query_parameters.merge(decision_template_id: decision_template.id, layout_view: "list"))
else
  decision_template_path(decision_template)
end

LinkTo(href: href, data: { turbo_frame: "_top", action: "click->fui-item-list#select" }) {
  Wrapper(html_class: "note-card", data: { "fui-item-list-target": "item", item_id: decision_template.id }) {
    Wrapper(html_class: "note-card-title") { text decision_template.name }
    Wrapper(html_class: "note-card-meta") {
      Label(color: :blue, size: :mini) { text "template" }
    }
    Wrapper(html_class: "note-card-meta") {
      text decision_template.updated_at&.strftime("%Y-%m-%d %H:%M")
    }
  }
}
