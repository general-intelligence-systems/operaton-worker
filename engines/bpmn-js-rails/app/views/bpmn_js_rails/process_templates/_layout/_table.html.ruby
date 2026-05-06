Table(celled: true, striped: true, rows: @process_templates) { |c|
  c.column(:name, heading: "Name") { |process_template|
    LinkTo(href: process_template_path(process_template)) { text process_template.name }
  }
  c.column(:description, heading: "Description") { |process_template|
    text truncate(process_template.description.to_s, length: 60)
  }
  c.column(:processes, heading: "Processes") { |process_template|
    text process_template.processes.count.to_s
  }
  c.column(:updated_at, heading: "Updated") { |process_template|
    text time_ago_in_words(process_template.updated_at) + " ago"
  }
  c.column(:actions, heading: "Actions") { |process_template|
    HStack(spacing: 4) {
      Button(href: process_template_path(process_template), size: :mini, variant: :basic, icon: "eye")
      Button(href: edit_process_template_path(process_template), size: :mini, variant: :basic, icon: "edit")
      Form(url: create_process_process_template_path(process_template), method: :post, style: "display: inline;") {
        Button(size: :mini, variant: :primary, icon: "copy", type: :submit)
      }
    }
  }
}
