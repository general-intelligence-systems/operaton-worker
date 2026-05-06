Menu(attached: "top") {
  BackButton(href: element_templates_path(layout_view: "list"), icon: "arrow left")

  MenuItem(header: true) {
    text @element_template.name
  }

  SubMenu(position: "right") {
    MenuItem(href: edit_element_template_path(@element_template), icon: "edit") { text "Edit" }
    MenuItem(href: new_element_template_path, icon: "plus", data: { turbo_frame: "modal" }) { text "New Template" }
  }
}
