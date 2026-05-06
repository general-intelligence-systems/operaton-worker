Table(celled: true, striped: true, rows: @processes) { |c|
  c.column(:name, heading: "Name") { |process|
    LinkTo(href: process_path(process)) { text process.name }
  }
  c.column(:description, heading: "Description") { |process|
    text truncate(process.description.to_s, length: 60)
  }
  c.column(:status, heading: "Status") { |process|
    Label(color: process.status == "published" ? :green : :grey, size: :mini) { text process.status }
  }
  c.column(:version, heading: "Version") { |process| text process.version.to_s }
  c.column(:updated_at, heading: "Updated") { |process|
    text time_ago_in_words(process.updated_at) + " ago"
  }
  c.column(:actions, heading: "Actions") { |process|
    HStack(spacing: 4) {
      Button(href: process_path(process), size: :mini, variant: :basic, icon: "eye")
      Button(href: edit_process_path(process), size: :mini, variant: :basic, icon: "edit")
    }
  }
}
