Menu(attached: "top") {
  BackButton(href: operaton.resource_index_path(resource: @resource_name), icon: "arrow left")
  MenuItem(header: true) { text "New #{resource_title(@resource_name)}" }
}

if @error.present?
  Message(color: :red, attached: true) {
    Paragraph { text @error }
  }
end

Partial("form")
