Table(celled: true, striped: true, rows: @element_templates) { |c|
  c.column(:name, heading: "Name") { |element_template|
    LinkTo(href: element_template_path(element_template)) { text element_template.name }
  }
  c.column(:template_id, heading: "Template ID") { |element_template|
    text element_template.template_id
  }
  c.column(:applies_to, heading: "Applies To") { |element_template|
    text Array(element_template.schema["appliesTo"]).join(", ")
  }
  c.column(:description, heading: "Description") { |element_template|
    text truncate(element_template.description.to_s, length: 60)
  }
  c.column(:updated_at, heading: "Updated") { |element_template|
    text time_ago_in_words(element_template.updated_at) + " ago"
  }
  c.column(:actions, heading: "Actions") { |element_template|
    HStack(spacing: 4) {
      Button(href: element_template_path(element_template), size: :mini, variant: :basic, icon: "eye")
      Button(href: edit_element_template_path(element_template), size: :mini, variant: :basic, icon: "edit")
    }
  }
}
