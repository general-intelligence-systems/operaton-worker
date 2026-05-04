# frozen_string_literal: true

module Operaton
  class Configuration
    attr_accessor :engine_url, :worker_id, :lock_duration, :poll_interval, :max_tasks, :app_url

    def initialize
      @engine_url    = "http://localhost:8080/engine-rest"
      @worker_id     = "kremlin-#{Socket.gethostname}"
      @lock_duration = 30_000  # milliseconds
      @poll_interval = 5       # seconds
      @max_tasks     = 10
      @app_url       = "http://localhost:3000"
    end
  end
end
