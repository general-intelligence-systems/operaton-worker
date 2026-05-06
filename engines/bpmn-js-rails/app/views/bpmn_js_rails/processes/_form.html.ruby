Form(model: process, url: process.persisted? ? process_path(process) : processes_path, class: "ui form bpmn-form") {
  if process.errors.any?
    Message(type: :error) { |c|
      c.header { text pluralize(process.errors.count, "error") + " prohibited this process from being saved" }
      process.errors.full_messages.each { |msg| Paragraph { text msg } }
    }
  end

  Menu(attached: "top") {
    BackButton(href: processes_path, icon: "arrow left")

    SubMenu(position: "right") {
      MenuItem {
        Button(variant: :primary, type: :submit, icon: "save", size: :small) {
          text process.persisted? ? "Update" : "Create"
        }
      }
    }
  }

  Wrapper(html_class: "bpmn-header-bar") {
    HStack(spacing: 12, align: "end") {
      Wrapper(style: "flex: 1;") {
        TextField(:name, placeholder: "Process name")
      }
      Select(:status, BpmnJsRails::Process::STATUSES)
    }
    TextField(:description, placeholder: "Optional description")
  }

  Wrapper(html_class: "bpmn-content") {
    BpmnJsModeler(process, field_name: "process[xml]", element_template_chooser: true,
      element_templates: BpmnJsRails::ElementTemplate.all_templates_json + OperatonElementTemplateBuilder.all)
  }
}
