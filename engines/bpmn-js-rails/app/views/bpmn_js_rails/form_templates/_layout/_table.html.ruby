Table(celled: true, striped: true, rows: @form_templates) { |c|
  c.column(:name, heading: "Name") { |form_template|
    LinkTo(href: form_template_path(form_template)) { text form_template.name }
  }
  c.column(:description, heading: "Description") { |form_template|
    text truncate(form_template.description.to_s, length: 60)
  }
  c.column(:forms, heading: "Forms") { |form_template|
    text form_template.forms.count.to_s
  }
  c.column(:updated_at, heading: "Updated") { |form_template|
    text time_ago_in_words(form_template.updated_at) + " ago"
  }
  c.column(:actions, heading: "Actions") { |form_template|
    HStack(spacing: 4) {
      Button(href: form_template_path(form_template), size: :mini, variant: :basic, icon: "eye")
      Button(href: edit_form_template_path(form_template), size: :mini, variant: :basic, icon: "edit")
      Form(url: create_form_form_template_path(form_template), method: :post, style: "display: inline;") {
        Button(size: :mini, variant: :primary, icon: "copy", type: :submit)
      }
    }
  }
}
