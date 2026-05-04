# frozen_string_literal: true

require "operaton/client"
require "operaton/external_task_service"

module Operaton
  class Engine < ::Rails::Engine
    isolate_namespace Operaton

    # Autoload topic controllers from host app's app/topics/
    initializer "operaton.topics_path", before: :set_autoload_paths do |app|
      topics_path = app.root.join("app/topics")
      if topics_path.exist?
        app.config.autoload_paths    += [topics_path.to_s]
        app.config.eager_load_paths  += [topics_path.to_s]
      end
    end
  end
end
