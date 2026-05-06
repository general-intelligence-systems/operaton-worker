Menu(attached: "top") {
  BackButton(href: form_path(@form), icon: "arrow left")

  MenuItem(header: true) {
    text "#{@form.name} — Submissions"
  }

  SubMenu(position: "right") {
    if @form.current_version.present?
      MenuItem(href: new_form_form_submission_path(@form), icon: "plus") { text "New Submission" }
    end
  }
}

Table(celled: true, striped: true, rows: @form_submissions) { |c|
  c.column(:id, heading: "#") { |sub|
    LinkTo(href: form_form_submission_path(@form, sub)) { text "##{sub.id}" }
  }
  c.column(:version, heading: "Version") { |sub|
    Label(size: :mini) { text "v#{sub.form_version.version_number}" }
  }
  c.column(:status, heading: "Status") { |sub|
    Label(color: sub.submitted? ? :green : :yellow, size: :mini) { text sub.status }
  }
  c.column(:submitted_at, heading: "Submitted") { |sub|
    if sub.submitted_at.present?
      text time_ago_in_words(sub.submitted_at) + " ago"
    else
      text "—"
    end
  }
  c.column(:updated_at, heading: "Updated") { |sub|
    text time_ago_in_words(sub.updated_at) + " ago"
  }
  c.column(:actions, heading: "Actions") { |sub|
    HStack(spacing: 4) {
      Button(href: form_form_submission_path(@form, sub), size: :mini, variant: :basic, icon: "eye")
      if sub.draft?
        Button(href: edit_form_form_submission_path(@form, sub), size: :mini, variant: :basic, icon: "edit")
      end
    }
  }
}
