# frozen_string_literal: true

# Import Camunda sample element templates from the bundled JSON file.
samples_path = BpmnJsRails::Engine.root.join("element-templates/camunda-modeler/all/samples.json")

if samples_path.exist?
  templates = JSON.parse(samples_path.read)
  templates.each do |template_json|
    BpmnJsRails::ElementTemplate.find_or_create_by!(template_id: template_json["id"]) do |t|
      t.name = template_json["name"]
      t.description = "Imported from Camunda samples"
      t.schema = template_json
    end
  end
  puts "  Seeded #{templates.size} element templates"
end
