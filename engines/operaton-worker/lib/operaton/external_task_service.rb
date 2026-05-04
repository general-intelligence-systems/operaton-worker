# frozen_string_literal: true

require "async/http/internet"
require "async/service/managed/service"
require "json"
require "console"

module Operaton
  # Managed async service that polls Operaton for external tasks and
  # dispatches them to topic controller endpoints via HTTP POST.
  #
  # Architecture:
  #   1. GET /operaton/topics on the Rails app to discover topics
  #   2. POST fetchAndLock on the Operaton engine for those topics
  #   3. For each task, POST the raw Operaton JSON to
  #      /operaton/topics/<topic_name> on the Rails app (concurrently)
  #   4. The topic controller receives the task and enqueues a job
  #   5. The job reports completion/failure back to Operaton
  #
  # Lifecycle is managed by Async::Service — no manual start/stop,
  # no signal trapping. Task cancellation handles graceful shutdown.
  #
  class ExternalTaskService < Async::Service::Managed::Service
    HEADERS = [["content-type", "application/json"]].freeze

    def run(instance, evaluator)
      config   = Operaton.configuration
      app_url  = config.app_url.chomp("/")
      engine_url = config.engine_url.chomp("/")
      worker_id  = config.worker_id
      max_tasks  = config.max_tasks
      lock_duration = config.lock_duration
      interval  = config.poll_interval
      internet  = Async::HTTP::Internet.new

      Console.info(self, "Starting external task poller",
        worker_id: worker_id, app_url: app_url, engine_url: engine_url)

      Async do |task|
        loop do
          topics = discover_topics(internet, app_url)

          if topics.any?
            tasks = fetch_and_lock(internet, engine_url,
              worker_id: worker_id, max_tasks: max_tasks,
              lock_duration: lock_duration, topics: topics)

            if tasks&.any?
              Console.info(self, "Fetched #{tasks.size} task(s)")

              tasks.each do |external_task|
                task.async { dispatch(internet, app_url, external_task) }
              end
            end
          end

          sleep interval
        end
      ensure
        internet&.close
      end
    end

    private

    # GET /operaton/topics -> ["hello_world", "process_invoice", ...]
    def discover_topics(internet, app_url)
      response = internet.get("#{app_url}/operaton/topics")
      body = response.read

      unless response.success?
        Console.warn(self, "Topic discovery failed", status: response.status, body: body)
        return []
      end

      JSON.parse(body)
    rescue => error
      Console.error(self, "Topic discovery error", error: error)
      []
    end

    # POST /external-task/fetchAndLock on the Operaton engine
    def fetch_and_lock(internet, engine_url, worker_id:, max_tasks:, lock_duration:, topics:)
      url = "#{engine_url}/external-task/fetchAndLock"
      payload = JSON.generate({
        workerId: worker_id,
        maxTasks: max_tasks,
        topics: topics.map { |name|
          { topicName: name, lockDuration: lock_duration }
        },
      })

      response = internet.post(url, HEADERS, payload)
      body = response.read

      if response.success?
        JSON.parse(body)
      else
        Console.error(self, "fetchAndLock failed", status: response.status, body: body)
        nil
      end
    rescue => error
      Console.error(self, "fetchAndLock error", error: error)
      nil
    end

    # POST /operaton/topics/<topic_name> with raw Operaton task JSON
    def dispatch(internet, app_url, task)
      topic_name = task["topicName"]
      task_id    = task["id"]
      url        = "#{app_url}/operaton/topics/#{topic_name}"

      Console.info(self, "Dispatching task", task_id: task_id, topic: topic_name)

      response = internet.post(url, HEADERS, JSON.generate(task))
      response.read # consume body to release connection back to pool

      case response.status
      when 200..202
        Console.info(self, "Task accepted", task_id: task_id, topic: topic_name)
      when 404
        Console.warn(self, "No controller for topic", task_id: task_id, topic: topic_name)
      else
        Console.error(self, "Dispatch rejected", task_id: task_id, topic: topic_name, status: response.status)
      end
    rescue => error
      Console.error(self, "Dispatch error", task_id: task["id"], error: error)
    end
  end
end
