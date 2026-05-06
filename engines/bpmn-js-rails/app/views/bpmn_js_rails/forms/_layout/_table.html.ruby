Table(celled: true, striped: true, rows: @forms) { |c|
  c.column(:name, heading: "Name") { |form|
    LinkTo(href: form_path(form)) { text form.name }
  }
  c.column(:description, heading: "Description") { |form|
    text truncate(form.description.to_s, length: 60)
  }
  c.column(:status, heading: "Status") { |form|
    Label(color: form.status == "published" ? :green : :grey, size: :mini) { text form.status }
  }
  c.column(:version, heading: "Version") { |form|
    version = form.current_version_number
    text version > 0 ? "v#{version}" : "—"
  }
  c.column(:submissions, heading: "Submissions") { |form|
    count = form.form_submissions.count
    if count > 0
      LinkTo(href: form_form_submissions_path(form)) { text count.to_s }
    else
      text "0"
    end
  }
  c.column(:updated_at, heading: "Updated") { |form|
    text time_ago_in_words(form.updated_at) + " ago"
  }
  c.column(:actions, heading: "Actions") { |form|
    HStack(spacing: 4) {
      Button(href: form_path(form), size: :mini, variant: :basic, icon: "eye")
      Button(href: edit_form_path(form), size: :mini, variant: :basic, icon: "edit")
    }
  }
}
