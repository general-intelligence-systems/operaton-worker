# frozen_string_literal: true

# Generates Camunda Platform element template JSON hashes from registered
# OperatonJob subclasses. Each job with an operaton_topic produces a service
# task template pre-configured with camunda:type="external" and the topic name.
class OperatonElementTemplateBuilder
  def self.all
    OperatonJob.descendants.filter_map do |job_class|
      next unless job_class.operaton_topic.present?

      {
        "$schema" => "https://unpkg.com/@camunda/element-templates-json-schema/resources/schema.json",
        "name" => job_class.name.titleize.sub(/ Job$/, ""),
        "id" => "operaton.worker.#{job_class.operaton_topic}",
        "appliesTo" => ["bpmn:ServiceTask"],
        "properties" => [
          {
            "label" => "Implementation Type",
            "type" => "String",
            "value" => "external",
            "editable" => false,
            "binding" => { "type" => "property", "name" => "camunda:type" }
          },
          {
            "label" => "Topic",
            "type" => "String",
            "value" => job_class.operaton_topic,
            "editable" => false,
            "binding" => { "type" => "property", "name" => "camunda:topic" }
          }
        ]
      }
    end
  end
end
