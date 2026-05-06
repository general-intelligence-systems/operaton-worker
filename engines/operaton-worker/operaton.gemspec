# frozen_string_literal: true

Gem::Specification.new do |spec|
  spec.name        = "operaton-worker"
  spec.version     = "0.1.0"
  spec.authors     = ["Nathan"]
  spec.summary     = "Rails engine for Operaton (Camunda 7) BPMN workflow integration"
  spec.description = "Provides an external task worker, client, and job base class for integrating Rails applications with the Operaton BPMN engine."
  spec.license     = "MIT"

  spec.required_ruby_version = ">= 3.2"

  spec.files = Dir.chdir(File.expand_path(__dir__)) do
    Dir["{app,config,data,lib}/**/*", "operaton.gemspec"]
  end

  spec.add_dependency "rails", ">= 8.0"
  spec.add_dependency "async-http"
  spec.add_dependency "async-service"
  spec.add_dependency "json_schemer", "~> 2.5"
  spec.add_dependency "nokogiri"
  spec.add_dependency "string_builder", "~> 1.2"
end
