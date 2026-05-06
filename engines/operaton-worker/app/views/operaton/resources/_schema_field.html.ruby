case field[:type]
when :object
  Accordion(open: field[:open]) { |a|
    a.title { text field[:label] }
    Segment(basic: true, style: "border-left: 2px solid #ddd; margin-left: 1em; padding-left: 1em;") {
      field[:fields].each do |f|
        Partial(partial: "schema_field", locals: { field: f })
      end
    }
  }

when :array
  path = field[:path]
  name = field[:label]
  items_type = field[:items_type]
  items_schema = field[:items_schema]

  Segment(basic: true) {
    Label(basic: true, size: :small) { text "#{name} (#{items_type || "object"}[])" }

    if items_type == "string" || items_type == "integer"
      field[:values].each do |item|
        HStack(spacing: 4, align: "center") {
          Input(placeholder: name.singularize, value: item.to_s, name: "#{path}[]",
                input_type: items_type == "integer" ? "number" : "text")
        }
      end
      Input(placeholder: "Add #{name.singularize}...", name: "#{path}[]",
            input_type: items_type == "integer" ? "number" : "text")
    else
      obj_properties = items_schema["properties"] || {}
      if obj_properties.any?
        Accordion { |a|
          a.title { text "Add #{name.singularize}" }
          obj_properties.each do |pname, _pschema|
            Wrapper(html_class: "field") {
              Label(size: :small) { text pname }
              Input(placeholder: pname, name: "#{path}[][#{pname}]")
            }
          end
        }
      else
        Input(placeholder: "Add #{name.singularize} (JSON)...", name: "#{path}[]")
      end
    end
  }

when :map
  path = field[:path]
  name = field[:label]

  Segment(basic: true) {
    Label(basic: true, size: :small) { text "#{name} (map)" }

    field[:values].each do |(k, v)|
      HStack(spacing: 4, align: "center") {
        Input(placeholder: "key", value: k.to_s, name: "#{path}[keys][]")
        Input(placeholder: "value", value: v.to_s, name: "#{path}[values][]")
      }
    end

    HStack(spacing: 4, align: "center") {
      Input(placeholder: "key", name: "#{path}[keys][]")
      Input(placeholder: "value", name: "#{path}[values][]")
    }
  }

else
  if field[:method] == :select
    choices = field[:choices]
    opts = (field[:options] || {}).compact
    Wrapper(html_class: "field") {
      Label(size: :small) { text opts[:label] || field[:attr].to_s }
      Dropdown(selection: true, name: opts[:name], default_value: opts[:selected], placeholder: "Select...") {
        choices.each do |label, value|
          Wrapper(html_class: "item", data: { value: value }) { text label }
        end
      }
      if opts[:hint].present?
        Text(size: :small, color: "grey") { text opts[:hint].to_s.truncate(200) }
      end
    }
  elsif field[:method] == :check_box
    opts = (field[:options] || {}).compact
    Wrapper(html_class: "field") {
      Checkbox(type: :toggle, label_text: opts[:label] || field[:attr].to_s,
               name: opts[:name], checked: opts[:checked])
      if opts[:hint].present?
        Text(size: :small, color: "grey") { text opts[:hint].to_s.truncate(200) }
      end
    }
  else
    opts = (field[:options] || {}).compact
    Wrapper(html_class: "field #{"required" if opts[:required]}") {
      Label(size: :small) { text opts[:label] || field[:attr].to_s }
      Input(placeholder: opts[:label] || field[:attr].to_s,
            value: opts[:value].to_s,
            name: opts[:name],
            input_type: field[:method] == :number_field ? "number" : "text")
      if opts[:hint].present?
        Text(size: :small, color: "grey") { text opts[:hint].to_s.truncate(200) }
      end
    }
  end
end
