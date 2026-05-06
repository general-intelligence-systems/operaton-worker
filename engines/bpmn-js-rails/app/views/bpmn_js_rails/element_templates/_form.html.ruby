Form(model: element_template, url: element_template.persisted? ? element_template_path(element_template) : element_templates_path, class: "ui form bpmn-form") {
  if element_template.errors.any?
    Message(type: :error) { |c|
      c.header { text pluralize(element_template.errors.count, "error") + " prohibited this template from being saved" }
      element_template.errors.full_messages.each { |msg| Paragraph { text msg } }
    }
  end

  Menu(attached: "top") {
    BackButton(href: element_templates_path, icon: "arrow left")

    SubMenu(position: "right") {
      MenuItem {
        Button(variant: :primary, type: :submit, icon: "save", size: :small) {
          text element_template.persisted? ? "Update" : "Create"
        }
      }
    }
  }

  Wrapper(html_class: "bpmn-header-bar") {
    HStack(spacing: 12, align: "end") {
      Wrapper(style: "flex: 1;") {
        TextField(:name, placeholder: "Template name")
      }
      Wrapper(style: "flex: 1;") {
        TextField(:template_id, placeholder: "Template ID (e.g. com.example.MailTask)")
      }
    }
    TextField(:description, placeholder: "Optional description")
  }

  Wrapper(html_class: "bpmn-content", style: "padding: 1rem;") {
    label_tag "element_template_schema", "Schema (JSON)", class: "ui label"
    text_area_tag "element_template[schema]",
      JSON.pretty_generate(element_template.schema),
      rows: 20,
      style: "width: 100%; font-family: monospace; font-size: 13px; margin-top: 0.5rem;",
      id: "element_template_schema"
  }
}
