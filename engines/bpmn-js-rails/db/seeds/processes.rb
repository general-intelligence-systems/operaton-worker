# frozen_string_literal: true

# Re-use the Order Processing template XML if it exists, otherwise use default
template = BpmnJsRails::ProcessTemplate.find_by(name: "Order Processing")

BpmnJsRails::Process.find_or_create_by!(name: "Order Processing") do |p|
  p.description = "Main order processing workflow"
  p.xml = template&.xml || BpmnJsRails::Process::DEFAULT_XML
  p.status = "draft"
  p.process_template = template
end

puts "  Seeded 1 process"
