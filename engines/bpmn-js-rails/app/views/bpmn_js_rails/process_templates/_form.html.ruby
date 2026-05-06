Form(model: process_template, url: process_template.persisted? ? process_template_path(process_template) : process_templates_path, class: "ui form bpmn-form") {
  if process_template.errors.any?
    Message(type: :error) { |c|
      c.header { text pluralize(process_template.errors.count, "error") + " prohibited this template from being saved" }
      process_template.errors.full_messages.each { |msg| Paragraph { text msg } }
    }
  end

  Menu(attached: "top") {
    BackButton(href: process_templates_path, icon: "arrow left")

    SubMenu(position: "right") {
      MenuItem {
        Button(variant: :primary, type: :submit, icon: "save", size: :small) {
          text process_template.persisted? ? "Update" : "Create"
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
    BpmnJsModeler(process_template, field_name: "process_template[xml]", element_template_chooser: true,
      element_templates: BpmnJsRails::ElementTemplate.all_templates_json + OperatonElementTemplateBuilder.all)
  }
}
