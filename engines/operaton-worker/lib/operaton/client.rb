# frozen_string_literal: true

require "async"
require "async/http/internet"
require "json"
require "console"

module Operaton
  # HTTP client for the Operaton (Camunda 7) REST API.
  #
  # Every public method wraps its body in Sync {} so the client works
  # from both async contexts (the poller service) and sync contexts
  # (ActiveJob callbacks, controllers).
  #
  # For the hot-path poller, ExternalTaskService uses its own persistent
  # Async::HTTP::Internet instance directly — this client is for the
  # infrequent calls from jobs and controllers.
  #
  class Client
    HEADERS = [["content-type", "application/json"]].freeze

    attr_reader :engine_url, :worker_id, :lock_duration, :max_tasks

    def initialize(
      engine_url:    Operaton.configuration.engine_url,
      worker_id:     Operaton.configuration.worker_id,
      lock_duration: Operaton.configuration.lock_duration,
      max_tasks:     Operaton.configuration.max_tasks
    )
      @engine_url    = engine_url.chomp("/")
      @worker_id     = worker_id
      @lock_duration = lock_duration
      @max_tasks     = max_tasks
    end

    # Poll for external tasks and lock them.
    #
    #   tasks = client.fetch_and_lock([
    #     { topic_name: "process_invoice", lock_duration: 30000 }
    #   ])
    #
    def fetch_and_lock(topics)
      post("/external-task/fetchAndLock", {
        workerId: worker_id,
        maxTasks: max_tasks,
        topics: topics.map { |t|
          { topicName: t[:topic_name], lockDuration: t[:lock_duration] || lock_duration }
        },
      })
    end

    # Report successful completion of an external task.
    #
    #   client.complete("task-id-123", { approved: true })
    #
    def complete(external_task_id, variables = {})
      post("/external-task/#{external_task_id}/complete", {
        workerId: worker_id,
        variables: serialize_variables(variables),
      })
    end

    # Report a failure on an external task.
    #
    #   client.failure("task-id-123", "Something broke", retries: 2, retry_timeout: 10_000)
    #
    def failure(external_task_id, error_message, retries: 0, retry_timeout: 10_000)
      post("/external-task/#{external_task_id}/failure", {
        workerId: worker_id,
        errorMessage: error_message,
        retries: retries,
        retryTimeout: retry_timeout,
      })
    end

    # Report a BPMN error (triggers error boundary events in the process).
    #
    #   client.bpmn_error("task-id-123", "INVOICE_INVALID")
    #
    def bpmn_error(external_task_id, error_code, error_message: nil, variables: {})
      post("/external-task/#{external_task_id}/bpmnError", {
        workerId: worker_id,
        errorCode: error_code,
        errorMessage: error_message,
        variables: serialize_variables(variables),
      })
    end

    # Start a new process instance.
    #
    #   client.start_process("order-process", { orderId: "12345" })
    #
    def start_process(process_key, variables = {})
      post("/process-definition/key/#{process_key}/start", {
        variables: serialize_variables(variables),
      })
    end

    private

    def post(path, body)
      Sync do
        internet = Async::HTTP::Internet.new

        begin
          url = "#{engine_url}#{path}"
          response = internet.post(url, HEADERS, JSON.generate(body))
          status = response.status
          response_body = response.read

          case status
          when 204
            nil
          when 200..299
            JSON.parse(response_body)
          else
            raise "Operaton API error #{status} on #{path}: #{response_body}"
          end
        ensure
          internet.close
        end
      end
    end

    # Convert a simple Ruby hash into Operaton typed process variables.
    #
    #   serialize_variables({ approved: true, amount: 42.5 })
    #   # => { "approved" => { "value" => true, "type" => "Boolean" },
    #   #      "amount"   => { "value" => 42.5, "type" => "Double" } }
    #
    def serialize_variables(hash)
      hash.each_with_object({}) do |(key, value), vars|
        vars[key.to_s] = { "value" => value, "type" => infer_type(value) }
      end
    end

    def infer_type(value)
      case value
      when TrueClass, FalseClass then "Boolean"
      when Integer               then "Long"
      when Float                 then "Double"
      when Hash, Array           then "Json"
      else                            "String"
      end
    end
  end
end
