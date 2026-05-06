Menu(attached: "top") {
  BackButton(href: form_templates_path(layout_view: "list"), icon: "arrow left")

  MenuItem(header: true) {
    text @form_template.name
  }

  SubMenu(position: "right") {
    MenuItem(href: edit_form_template_path(@form_template), icon: "edit") { text "Edit" }
    MenuItem(href: new_form_template_path, icon: "plus", data: { turbo_frame: "modal" }) { text "New Template" }
    MenuItem {
      Form(url: create_form_form_template_path(@form_template), method: :post, style: "display: inline;") {
        Button(variant: :primary, size: :small, icon: "copy", type: :submit) { text "Create Form" }
      }
    }
  }
}
