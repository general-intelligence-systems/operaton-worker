# frozen_string_literal: true

module BpmnJsRails
  class Engine < ::Rails::Engine
    isolate_namespace BpmnJsRails

    initializer "bpmn_js_rails.assets" do |app|
      app.config.assets.paths << root.join("app/assets/builds")
      app.config.assets.paths << root.join("app/assets/stylesheets")
      app.config.assets.paths << root.join("app/javascript")
    end

    initializer "bpmn_js_rails.importmap", before: "importmap" do |app|
      if app.config.respond_to?(:importmap)
        app.config.importmap.paths << Engine.root.join("config/importmap.rb")
      end
    end

    initializer "bpmn_js_rails.helpers" do
      ActiveSupport.on_load(:action_view) do
        include BpmnJsRails::ViewHelper
      end
    end

    # Engine seeds are loaded by the host app's db/seeds.rb via:
    #   BpmnJsRails::Engine.load_seed
    def self.load_seed
      seed_file = root.join("db/seeds.rb")
      load(seed_file) if seed_file.exist?
    end

  end
end
