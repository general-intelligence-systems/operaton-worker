Form(model: decision_template, url: decision_template.persisted? ? decision_template_path(decision_template) : decision_templates_path, class: "ui form bpmn-form") {
  if decision_template.errors.any?
    Message(type: :error) { |c|
      c.header { text pluralize(decision_template.errors.count, "error") + " prohibited this template from being saved" }
      decision_template.errors.full_messages.each { |msg| Paragraph { text msg } }
    }
  end

  Menu(attached: "top") {
    BackButton(href: decision_templates_path, icon: "arrow left")

    SubMenu(position: "right") {
      MenuItem {
        Button(variant: :primary, type: :submit, icon: "save", size: :small) {
          text decision_template.persisted? ? "Update" : "Create"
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
    DmnJsModeler(decision_template, field_name: "decision_template[xml]")
  }
}
