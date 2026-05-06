list_layout = controller_name == "forms" && action_name == "index" && params[:layout_view] == "list"

href = if list_layout
  url_for(request.query_parameters.merge(form_id: form.id, layout_view: "list"))
else
  form_path(form)
end

LinkTo(href: href, data: { turbo_frame: "_top", action: "click->fui-item-list#select" }) {
  Wrapper(html_class: "note-card", data: { "fui-item-list-target": "item", item_id: form.id }) {
    Wrapper(html_class: "note-card-title") { text form.name }
    Wrapper(html_class: "note-card-meta") {
      Label(color: form.status == "published" ? :green : :grey, size: :mini) { text form.status }
    }
    Wrapper(html_class: "note-card-meta") {
      text form.updated_at&.strftime("%Y-%m-%d %H:%M")
    }
  }
}
