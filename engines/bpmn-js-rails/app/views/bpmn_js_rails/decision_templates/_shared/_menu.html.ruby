Menu(attached: "top") {
  BackButton(href: decision_templates_path(layout_view: "list"), icon: "arrow left")

  MenuItem(header: true) {
    text @decision_template.name
  }

  SubMenu(position: "right") {
    MenuItem(href: edit_decision_template_path(@decision_template), icon: "edit") { text "Edit" }
    MenuItem(href: new_decision_template_path, icon: "plus", data: { turbo_frame: "modal" }) { text "New Template" }
    MenuItem {
      Form(url: create_decision_decision_template_path(@decision_template), method: :post, style: "display: inline;") {
        Button(variant: :primary, size: :small, icon: "copy", type: :submit) { text "Create Decision" }
      }
    }
  }
}
