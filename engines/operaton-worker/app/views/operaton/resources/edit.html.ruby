Menu(attached: "top") {
  BackButton(href: operaton.resource_show_path(resource: @resource_name, id: params[:id]), icon: "arrow left")
  MenuItem(header: true) { text "Edit #{resource_title(@resource_name)}: #{params[:id]}" }
}

if @error.present?
  Message(color: :red, attached: true) {
    Paragraph { text @error }
  }
end

Partial("form")
