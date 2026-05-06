Menu(attached: "top") {
  BackButton(href: decisions_path(layout_view: "list"), icon: "arrow left")

  MenuItem(header: true) {
    text @decision.name
  }

  SubMenu(position: "right") {
    MenuItem(href: edit_decision_path(@decision), icon: "edit") { text "Edit" }
    MenuItem(href: new_decision_path, icon: "plus") { text "New Decision" }
    MenuItem {
      Form(url: save_as_template_decision_path(@decision), method: :post, style: "display: inline;") {
        Button(size: :small, icon: "bookmark", type: :submit) { text "Save as Template" }
      }
    }
  }
}
