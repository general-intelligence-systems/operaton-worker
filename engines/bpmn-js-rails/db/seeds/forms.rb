# frozen_string_literal: true

template = BpmnJsRails::FormTemplate.find_by(name: "Contact Form")

BpmnJsRails::Form.find_or_create_by!(name: "Contact Us") do |f|
  f.description = "Public contact form"
  f.schema = template&.schema || { "type" => "default", "components" => [] }
  f.status = "draft"
  f.form_template = template
end

puts "  Seeded 1 form"
