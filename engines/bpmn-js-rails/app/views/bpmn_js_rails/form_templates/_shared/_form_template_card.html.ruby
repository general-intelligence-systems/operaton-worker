list_layout = controller_name == "form_templates" && action_name == "index" && params[:layout_view] == "list"

href = if list_layout
  url_for(request.query_parameters.merge(form_template_id: form_template.id, layout_view: "list"))
else
  form_template_path(form_template)
end

LinkTo(href: href, data: { turbo_frame: "_top", action: "click->fui-item-list#select" }) {
  Wrapper(html_class: "note-card", data: { "fui-item-list-target": "item", item_id: form_template.id }) {
    Wrapper(html_class: "note-card-title") { text form_template.name }
    Wrapper(html_class: "note-card-meta") {
      Label(color: :blue, size: :mini) { text "template" }
    }
    Wrapper(html_class: "note-card-meta") {
      text form_template.updated_at&.strftime("%Y-%m-%d %H:%M")
    }
  }
}
