Form(model: decision, url: decision.persisted? ? decision_path(decision) : decisions_path, class: "ui form bpmn-form") {
  if decision.errors.any?
    Message(type: :error) { |c|
      c.header { text pluralize(decision.errors.count, "error") + " prohibited this decision from being saved" }
      decision.errors.full_messages.each { |msg| Paragraph { text msg } }
    }
  end

  Menu(attached: "top") {
    BackButton(href: decisions_path, icon: "arrow left")

    SubMenu(position: "right") {
      MenuItem {
        Button(variant: :primary, type: :submit, icon: "save", size: :small) {
          text decision.persisted? ? "Update" : "Create"
        }
      }
    }
  }

  Wrapper(html_class: "bpmn-header-bar") {
    HStack(spacing: 12, align: "end") {
      Wrapper(style: "flex: 1;") {
        TextField(:name, placeholder: "Decision name")
      }
      Select(:status, BpmnJsRails::Decision::STATUSES)
    }
    TextField(:description, placeholder: "Optional description")
  }

  Wrapper(html_class: "bpmn-content") {
    DmnJsModeler(decision, field_name: "decision[xml]")
  }
}
