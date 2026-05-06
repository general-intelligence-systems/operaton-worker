# frozen_string_literal: true

module Operaton
  # Single controller that handles all external task topics.
  #
  # Job classes declare their topic via `self.operaton_topic`:
  #
  #   class ProcessInvoiceJob < OperatonJob
  #     self.operaton_topic = "process_invoice"
  #
  #     def execute
  #       # ...
  #     end
  #   end
  #
  # The controller dynamically resolves the job class from the
  # requested topic name — no per-topic controller files needed.
  #
  # Endpoints:
  #   GET  /operaton/topics              -> lists registered topics
  #   POST /operaton/topics/process_invoice -> dispatches to ProcessInvoiceJob
  #
  class TopicController < ActionController::API
    # GET /operaton/topics
    # Returns topic names from all OperatonJob subclasses.
    def index
      render json: self.class.discover_topics
    end

    # POST /operaton/topics/:topic_name
    # Looks up the job class by operaton_topic and enqueues it.
    def create
      job_class = self.class.job_class_for(params[:topic_name])

      unless job_class
        head :not_found
        return
      end

      job_class.perform_later(
        external_task_id: external_task_id,
        process_variables: process_variables,
      )
      head :accepted
    end

    def external_task_id
      task_payload["id"]
    end

    def process_variables
      @process_variables ||= deserialize_variables(task_payload["variables"] || {})
    end

    def task_payload
      @task_payload ||= JSON.parse(request.body.read)
    end

    def complete_task(variables = {})
      operaton_client.complete(external_task_id, variables)
    end

    def fail_task(error_message, retries: 0, retry_timeout: 10_000)
      operaton_client.failure(external_task_id, error_message, retries: retries, retry_timeout: retry_timeout)
    end

    # Returns sorted list of all registered topic names.
    def self.discover_topics
      OperatonJob.descendants
        .filter_map(&:operaton_topic)
        .uniq.sort
    end

    # Finds the OperatonJob subclass registered for the given topic.
    def self.job_class_for(topic_name)
      OperatonJob.descendants.find { |j| j.operaton_topic == topic_name }
    end

    private

      def operaton_client
        @operaton_client ||= Operaton::Client.new
      end

      # Deserialize Operaton typed variables into plain Ruby values.
      # Keys are transformed from camelCase to snake_case to follow Ruby convention.
      # Json-typed values are parsed and their nested keys are also snake_cased.
      def deserialize_variables(vars)
        vars.each_with_object({}) do |(key, meta), hash|
          value = meta["value"]
          if meta["type"] == "Json" && value.is_a?(String)
            value = JSON.parse(value) rescue value
            value = snakecase_json(value)
          end
          hash[key.underscore] = value
        end
      end

      # Recursively transform keys from camelCase to snake_case in
      # deserialized JSON values.
      def snakecase_json(value)
        case value
        when Hash  then value.deep_transform_keys(&:underscore)
        when Array then value.map { |el| snakecase_json(el) }
        else value
        end
      end
  end
end
