Table(celled: true, striped: true, rows: @decisions) { |c|
  c.column(:name, heading: "Name") { |decision|
    LinkTo(href: decision_path(decision)) { text decision.name }
  }
  c.column(:description, heading: "Description") { |decision|
    text truncate(decision.description.to_s, length: 60)
  }
  c.column(:status, heading: "Status") { |decision|
    Label(color: decision.status == "published" ? :green : :grey, size: :mini) { text decision.status }
  }
  c.column(:version, heading: "Version") { |decision| text decision.version.to_s }
  c.column(:updated_at, heading: "Updated") { |decision|
    text time_ago_in_words(decision.updated_at) + " ago"
  }
  c.column(:actions, heading: "Actions") { |decision|
    HStack(spacing: 4) {
      Button(href: decision_path(decision), size: :mini, variant: :basic, icon: "eye")
      Button(href: edit_decision_path(decision), size: :mini, variant: :basic, icon: "edit")
    }
  }
}
