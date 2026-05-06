Menu(attached: "top") {
  BackButton(href: forms_path(layout_view: "list"), icon: "arrow left")

  MenuItem(header: true) {
    text @form.name
  }

  if @form.current_version.present?
    MenuItem {
      Label(size: :mini) { text "v#{@form.current_version_number}" }
    }
  end

  SubMenu(position: "right") {
    MenuItem(href: form_form_submissions_path(@form), icon: "file alternate") { text "Submissions" }
    MenuItem(href: edit_form_path(@form), icon: "edit") { text "Edit" }
    MenuItem(href: new_form_path, icon: "plus") { text "New Form" }
    MenuItem {
      Form(url: save_as_template_form_path(@form), method: :post, style: "display: inline;") {
        Button(size: :small, icon: "bookmark", type: :submit) { text "Save as Template" }
      }
    }
    unless @form.published?
      MenuItem {
        Form(model: @form, url: publish_form_path(@form), method: :post, style: "display: inline;") {
          Button(color: :green, type: :submit, icon: "check", size: :small) { text "Publish" }
        }
      }
    end
  }
}
