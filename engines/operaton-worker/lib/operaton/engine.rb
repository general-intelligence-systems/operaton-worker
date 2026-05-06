# frozen_string_literal: true

require "operaton/client"
require "operaton/poller_service"

module Operaton
  class Engine < ::Rails::Engine
    isolate_namespace Operaton

    # Eager-load job classes so OperatonJob.descendants is populated
    # for topic discovery via operaton_topic.
    initializer "operaton.eager_load_jobs" do |app|
      app.config.after_initialize do
        jobs_path = app.root.join("app/jobs")
        Rails.autoloaders.main.eager_load_dir(jobs_path) if jobs_path.exist?
      end
    end
  end
end
