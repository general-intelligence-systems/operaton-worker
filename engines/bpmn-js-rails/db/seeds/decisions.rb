# frozen_string_literal: true

template = BpmnJsRails::DecisionTemplate.find_by(name: "Discount Decision")

BpmnJsRails::Decision.find_or_create_by!(name: "Discount Decision") do |d|
  d.description = "Calculates discount percentage based on order total and customer type"
  d.xml = template&.xml || BpmnJsRails::Decision::DEFAULT_XML
  d.status = "draft"
  d.decision_template = template
end

puts "  Seeded 1 decision"
