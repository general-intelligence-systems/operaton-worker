Form(model: form_template, url: form_template.persisted? ? form_template_path(form_template) : form_templates_path, class: "ui form bpmn-form") {
  if form_template.errors.any?
    Message(type: :error) { |c|
      c.header { text pluralize(form_template.errors.count, "error") + " prohibited this template from being saved" }
      form_template.errors.full_messages.each { |msg| Paragraph { text msg } }
    }
  end

  Menu(attached: "top") {
    BackButton(href: form_templates_path, icon: "arrow left")

    SubMenu(position: "right") {
      MenuItem {
        Button(variant: :primary, type: :submit, icon: "save", size: :small) {
          text form_template.persisted? ? "Update" : "Create"
        }
      }
    }
  }

  Wrapper(html_class: "bpmn-header-bar") {
    HStack(spacing: 12, align: "end") {
      Wrapper(style: "flex: 1;") {
        TextField(:name, placeholder: "Template name")
      }
    }
    TextField(:description, placeholder: "Optional description")
  }

  Wrapper(html_class: "bpmn-content") {
    FormJsEditor(form_template, field_name: "form_template[schema]")
  }
}
