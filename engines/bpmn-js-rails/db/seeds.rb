# frozen_string_literal: true

puts "Seeding BpmnJsRails..."

seeds_dir = File.expand_path("seeds", __dir__)

# Load order matters: templates before instances
%w[
  element_templates
  process_templates
  processes
  decision_templates
  decisions
  form_templates
  forms
].each do |seed_file|
  load File.join(seeds_dir, "#{seed_file}.rb")
end

puts "BpmnJsRails seeding complete."
