# frozen_string_literal: true

require "async"
require "async/http/internet"
require "json"
require "securerandom"
require "console"
require "active_support/core_ext/string/inflections"
require "active_support/core_ext/hash/keys"
require "operaton/error"
require "operaton/api"

module Operaton
  # HTTP client for the Operaton (Camunda 7) REST API.
  #
  # Provides two layers of API access:
  #
  # Layer 1 — Convenience methods (hand-written, ergonomic):
  #   client.fetch_and_lock([{ topic_name: "invoice", lock_duration: 30000 }])
  #   client.complete("task-123", { approved: true })
  #   client.failure("task-123", "Something broke")
  #   client.start_process("order-process", { orderId: "12345" })
  #
  # Layer 2 — Full API (runtime-generated from OpenAPI schema):
  #   client.api.external_task.fetchAndLock.post(workerId: "w1", maxTasks: 10, topics: [...])
  #   client.api.external_task("task-123").complete.post(workerId: "w1")
  #   client.api.process_definition.key("order-process").start.post(variables: {})
  #   client.api.deployment.get(firstResult: 0, maxResults: 10)
  #   client.api.task.get(assignee: "john")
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

    # -- Full API (runtime-generated from OpenAPI schema) ----------------

    # Returns a Gateway that provides method-chained access to every
    # Operaton REST API endpoint. Chains are validated against the
    # official OpenAPI path tree and terminated by .get(), .post(),
    # .put(), or .delete().
    #
    #   client.api.external_task.fetchAndLock.post(...)
    #   client.api.process_definition.key("key").start.post(...)
    #   client.api.deployment.get(firstResult: 0, maxResults: 10)
    #
    def api
      Api::Gateway.new(self)
    end

    # -- Convenience methods (external task worker lifecycle) ------------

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

    # Report a failure on an external task (creates an incident in Operaton).
    #
    #   client.failure("task-id-123", "Something broke", retries: 2, retry_timeout: 10_000)
    #   client.failure("task-id-123", "Crash", error_details: "full backtrace here...")
    #
    def failure(external_task_id, error_message, retries: 0, retry_timeout: 10_000, error_details: nil)
      payload = {
        workerId: worker_id,
        errorMessage: error_message,
        retries: retries,
        retryTimeout: retry_timeout,
      }
      payload[:errorDetails] = error_details if error_details
      post("/external-task/#{external_task_id}/failure", payload)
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

    # Deploy a BPMN process definition to the Operaton engine.
    #
    #   client.deploy_process("my-deployment", bpmn_xml_string)
    #   client.deploy_process("my-deployment", bpmn_xml_string, filename: "order.bpmn")
    #
    def deploy_process(deployment_name, bpmn_xml, filename: "process.bpmn")
      Sync do
        internet = Async::HTTP::Internet.new

        begin
          boundary = "----OperatonDeploy#{SecureRandom.hex(16)}"
          headers = [["content-type", "multipart/form-data; boundary=#{boundary}"]]

          body = build_multipart_body(boundary, {
            "deployment-name" => deployment_name,
            "enable-duplicate-filtering" => "true",
            "deploy-changed-only" => "true",
          }, filename, bpmn_xml)

          url = "#{engine_url}/deployment/create"
          response = internet.post(url, headers, [body])
          status = response.status
          response_body = response.read

          case status
          when 200..299
            response_body && !response_body.empty? ? JSON.parse(response_body) : {}
          else
            parsed = begin
              JSON.parse(response_body)
            rescue
              {}
            end
            raise ApiError.new(
              parsed["type"] || "DeploymentError",
              parsed["message"] || response_body.to_s[0..200],
              status: status
            )
          end
        ensure
          internet.close
        end
      end
    end

    # Get a historical process instance (includes completed instances).
    #
    #   client.history_process_instance("instance-id-123")
    #   # => { "id" => "...", "state" => "COMPLETED", ... }
    #
    def history_process_instance(process_instance_id)
      get("/history/process-instance/#{process_instance_id}")
    end

    # -- Low-level HTTP (used by Chain and convenience methods) ----------

    def get(path)
      request("GET", path)
    end

    def post(path, body = {})
      request("POST", path, body)
    end

    def put(path, body = {})
      request("PUT", path, body)
    end

    def delete(path)
      request("DELETE", path)
    end

    private

    def request(method, path, body = nil)
      Sync do
        internet = Async::HTTP::Internet.new

        begin
          url = "#{engine_url}#{path}"
          json_body = body ? JSON.generate(body) : nil

          response = case method
          when "GET"    then internet.get(url, HEADERS)
          when "POST"   then internet.post(url, HEADERS, json_body)
          when "PUT"    then internet.put(url, HEADERS, json_body)
          when "DELETE"  then internet.delete(url, HEADERS)
          else raise ArgumentError, "Unsupported HTTP method: #{method}"
          end

          status = response.status
          response_body = response.read

          case status
          when 204
            nil
          when 200..299
            response_body && !response_body.empty? ? JSON.parse(response_body) : {}
          else
            parsed = begin
              JSON.parse(response_body)
            rescue
              {}
            end
            raise ApiError.new(
              parsed["type"] || "RestException",
              parsed["message"] || response_body.to_s[0..200],
              status: status
            )
          end
        ensure
          internet.close
        end
      end
    end

    # Convert a simple Ruby hash into Operaton typed process variables.
    #
    # Keys are transformed from snake_case to camelCase to follow
    # BPMN/Java convention. Json-typed values (Hash, Array) are
    # serialized to JSON strings with their nested keys also camelCased.
    #
    #   serialize_variables({ invoice_id: "123", approved: true })
    #   # => { "invoiceId" => { "value" => "123", "type" => "String" },
    #   #      "approved"  => { "value" => true,  "type" => "Boolean" } }
    #
    def serialize_variables(hash)
      hash.each_with_object({}) do |(key, value), vars|
        camel_key = key.to_s.camelcase(:lower)
        type = infer_type(value)
        serialized_value = case type
        when "Json"   then camelize_json(value).to_json
        when "String" then value.to_s
        else value
        end

        vars[camel_key] = { "value" => serialized_value, "type" => type }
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

    # Build a multipart/form-data body string for deployment uploads.
    def build_multipart_body(boundary, fields, filename, file_content)
      parts = []

      fields.each do |name, value|
        parts << "--#{boundary}\r\n" \
                 "Content-Disposition: form-data; name=\"#{name}\"\r\n" \
                 "\r\n" \
                 "#{value}\r\n"
      end

      parts << "--#{boundary}\r\n" \
               "Content-Disposition: form-data; name=\"data\"; filename=\"#{filename}\"\r\n" \
               "Content-Type: application/octet-stream\r\n" \
               "\r\n" \
               "#{file_content}\r\n"

      parts << "--#{boundary}--\r\n"
      parts.join
    end

    # Recursively transform keys to camelCase inside JSON-typed values
    # (Hashes and Arrays) before serialization.
    def camelize_json(value)
      case value
      when Hash  then value.deep_transform_keys { |k| k.to_s.camelcase(:lower) }
      when Array then value.map { |el| camelize_json(el) }
      else value
      end
    end
  end
end
