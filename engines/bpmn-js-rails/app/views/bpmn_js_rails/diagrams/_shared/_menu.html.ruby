Menu(attached: "top") {
  BackButton(href: diagrams_path(layout_view: "list"), icon: "arrow left")

  MenuItem(header: true) {
    text @diagram.name
  }

  SubMenu(position: "right") {
    MenuItem(href: edit_diagram_path(@diagram), icon: "edit") { text "Edit" }
    MenuItem(href: new_diagram_path, icon: "plus") { text "New Diagram" }
  }
}
