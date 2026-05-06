Form(model: form, url: form.persisted? ? form_path(form) : forms_path, class: "ui form bpmn-form") {
  if form.errors.any?
    Message(type: :error) { |c|
      c.header { text pluralize(form.errors.count, "error") + " prohibited this form from being saved" }
      form.errors.full_messages.each { |msg| Paragraph { text msg } }
    }
  end

  Menu(attached: "top") {
    BackButton(href: forms_path, icon: "arrow left")

    SubMenu(position: "right") {
      if form.persisted?
        MenuItem {
          Label(color: form.published? ? :green : :grey, size: :small) { text form.status }
        }
        if form.current_version.present?
          MenuItem {
            Label(size: :small) { text "v#{form.current_version_number}" }
          }
        end
      end
      MenuItem {
        Button(variant: :primary, type: :submit, icon: "save", size: :small) {
          text form.persisted? ? "Update" : "Create"
        }
      }
    }
  }

  Wrapper(html_class: "bpmn-header-bar") {
    HStack(spacing: 12, align: "end") {
      Wrapper(style: "flex: 1;") {
        TextField(:name, placeholder: "Form name")
      }
    }
    TextField(:description, placeholder: "Optional description")
  }

  Wrapper(html_class: "bpmn-content") {
    FormJsEditor(form, field_name: "form[schema]")
  }
}
