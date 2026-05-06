Table(celled: true, striped: true, rows: @decision_templates) { |c|
  c.column(:name, heading: "Name") { |decision_template|
    LinkTo(href: decision_template_path(decision_template)) { text decision_template.name }
  }
  c.column(:description, heading: "Description") { |decision_template|
    text truncate(decision_template.description.to_s, length: 60)
  }
  c.column(:decisions, heading: "Decisions") { |decision_template|
    text decision_template.decisions.count.to_s
  }
  c.column(:updated_at, heading: "Updated") { |decision_template|
    text time_ago_in_words(decision_template.updated_at) + " ago"
  }
  c.column(:actions, heading: "Actions") { |decision_template|
    HStack(spacing: 4) {
      Button(href: decision_template_path(decision_template), size: :mini, variant: :basic, icon: "eye")
      Button(href: edit_decision_template_path(decision_template), size: :mini, variant: :basic, icon: "edit")
      Form(url: create_decision_decision_template_path(decision_template), method: :post, style: "display: inline;") {
        Button(size: :mini, variant: :primary, icon: "copy", type: :submit)
      }
    }
  }
}
