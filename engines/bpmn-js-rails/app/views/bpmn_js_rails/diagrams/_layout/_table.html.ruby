Table(celled: true, striped: true, rows: @processes) { |c|
  c.column(:name, heading: "Name") { |diagram|
    LinkTo(href: diagram_path(diagram)) { text diagram.name }
  }
  c.column(:description, heading: "Description") { |diagram|
    text truncate(diagram.description.to_s, length: 60)
  }
  c.column(:status, heading: "Status") { |diagram|
    Label(color: diagram.status == "published" ? :green : :grey, size: :mini) { text diagram.status }
  }
  c.column(:version, heading: "Version") { |diagram| text diagram.version.to_s }
  c.column(:updated_at, heading: "Updated") { |diagram|
    text time_ago_in_words(diagram.updated_at) + " ago"
  }
  c.column(:actions, heading: "Actions") { |diagram|
    HStack(spacing: 4) {
      Button(href: diagram_path(diagram), size: :mini, variant: :basic, icon: "eye")
      Button(href: edit_diagram_path(diagram), size: :mini, variant: :basic, icon: "edit")
    }
  }
}
