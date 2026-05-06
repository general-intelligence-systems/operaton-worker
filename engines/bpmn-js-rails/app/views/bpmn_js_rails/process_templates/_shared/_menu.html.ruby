Menu(attached: "top") {
  BackButton(href: process_templates_path(layout_view: "list"), icon: "arrow left")

  MenuItem(header: true) {
    text @process_template.name
  }

  SubMenu(position: "right") {
    MenuItem(href: edit_process_template_path(@process_template), icon: "edit") { text "Edit" }
    MenuItem(href: new_process_template_path, icon: "plus", data: { turbo_frame: "modal" }) { text "New Template" }
    MenuItem {
      Form(url: create_process_process_template_path(@process_template), method: :post, style: "display: inline;") {
        Button(variant: :primary, size: :small, icon: "copy", type: :submit) { text "Create Process" }
      }
    }
  }
}
