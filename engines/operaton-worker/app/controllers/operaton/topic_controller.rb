# frozen_string_literal: true

module Operaton
  # Abstract base class for topic controllers.
  #
  # Host apps define topics in app/topics/ as subclasses:
  #
  #   class HelloWorldTopic < Operaton::TopicController
  #     def create
  #       HelloWorldJob.perform_later(
  #         external_task_id: external_task_id,
  #         process_variables: process_variables,
  #       )
  #       head :accepted
  #     end
  #   end
  #
  # Endpoints:
  #   GET  /operaton/topics              -> lists discovered topics
  #   POST /operaton/topics/hello_world  -> dispatches to HelloWorldTopic#create
  #
  class TopicController < ActionController::API
    # GET /operaton/topics
    # Scans app/topics/ for *_topic.rb files and returns topic names.
    def index
      render json: self.class.discover_topics
    end

    # POST /operaton/topics/:topic_name
    # Subclasses implement this to handle incoming external tasks.
    def create
      raise NotImplementedError, "#{self.class.name} must implement #create"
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

    def self.discover_topics
      topics_dir = Rails.root.join("app/topics")

      if topics_dir.exist?
        Dir.glob(topics_dir.join("*_topic.rb"))
          .map { |f| File.basename(f, ".rb").delete_suffix("_topic") }.sort
      else
        []
      end
    end

    private

      def operaton_client
        @operaton_client ||= Operaton::Client.new
      end

      def deserialize_variables(vars)
        vars.each_with_object({}) do |(key, meta), hash|
          value = meta["value"]
          if meta["type"] == "Json" && value.is_a?(String)
            value = JSON.parse(value) rescue value
          end
          hash[key] = value
        end
      end
  end
end
