content_for(:head) { form_js_assets(:playground) }

Wrapper(id: "bpmn-app") {
  Menu(attached: "top") {
    BackButton(href: forms_path, icon: "arrow left")

    MenuItem { Header(size: 5) { text @form.persisted? ? @form.name : "Form Playground" } }

    if @form.persisted?
      SubMenu(position: "right") {
        MenuItem {
          Link(href: edit_form_path(@form), class: "ui button small") {
            text "Edit"
          }
        }
      }
    end
  }

  Wrapper(html_class: "bpmn-content") {
    FormJsPlayground(@form)
  }
}
