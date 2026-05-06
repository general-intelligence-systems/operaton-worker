# frozen_string_literal: true

require "nokogiri"

module Operaton
  # Parses a BPMN XML file to extract external task metadata.
  #
  # Useful for:
  #   - Validating that every external task in a BPMN file has a corresponding
  #     Ruby handler (topic controller + job class)
  #   - Discovering which topics a BPMN process defines
  #   - Code generation or scaffolding
  #
  # Supports:
  #   - Service tasks with camunda:type="external"
  #   - Send tasks with camunda:type="external"
  #   - Message end events with camunda:type="external"
  #
  # @example
  #   bpmn = Operaton::BpmnXml.new(File.open("process.bpmn"))
  #   bpmn.process_id      # => "OrderProcess"
  #   bpmn.topics          # => ["order_process", "payment"]
  #   bpmn.external_tasks  # => [#<Task id="ProcessOrder" topic="order_process">, ...]
  #
  class BpmnXml
    BPMN_NS    = "http://www.omg.org/spec/BPMN/20100524/MODEL"
    CAMUNDA_NS = "http://camunda.org/schema/1.0/bpmn"

    # @param io_or_string [IO, String, Pathname] BPMN XML content or file handle
    def initialize(io_or_string)
      @doc = Nokogiri::XML(io_or_string)
      @doc.remove_namespaces! if @doc.namespaces.any?
    end

    # The process definition key (the `id` attribute of the <process> element).
    # In Camunda/Operaton this is the key used to start process instances.
    #
    # @return [String]
    def process_id
      @doc.at_xpath("//process")&.[]("id")
    end

    # Human-readable process name.
    #
    # @return [String, nil]
    def process_name
      @doc.at_xpath("//process")&.[]("name")
    end

    # All external tasks defined in this BPMN file.
    #
    # @return [Array<Operaton::BpmnXml::Task>]
    def external_tasks
      @external_tasks ||= extract_external_tasks
    end

    # Unique topic names across all external tasks.
    #
    # @return [Array<String>]
    def topics
      external_tasks.map(&:topic).uniq.sort
    end

    # Task IDs (activity IDs) for external tasks matching a given topic.
    #
    # @param topic [String] the topic name to filter by
    # @return [Array<String>]
    def task_ids_for_topic(topic)
      external_tasks.select { |t| t.topic == topic }.map(&:id)
    end

    def to_s
      process_id || "(unnamed process)"
    end

    private

    def extract_external_tasks
      tasks = []

      # Service tasks and send tasks with camunda:type="external"
      @doc.xpath(
        '//serviceTask[@type="external"] | //sendTask[@type="external"]'
      ).each do |node|
        tasks << Task.new(id: node["id"], topic: node["topic"], name: node["name"])
      end

      # Message end events with camunda:type="external"
      @doc.xpath(
        '//endEvent/messageEventDefinition[@type="external"]'
      ).each do |child_node|
        parent = child_node.parent
        tasks << Task.new(
          id: parent["id"],
          topic: child_node["topic"],
          name: parent["name"],
        )
      end

      tasks
    end

    # Represents a single external task extracted from a BPMN file.
    class Task
      attr_reader :id, :topic, :name

      def initialize(id:, topic:, name: nil)
        @id    = id
        @topic = topic
        @name  = name
      end

      def to_s
        name || id
      end

      def inspect
        "#<#{self.class} id=#{id.inspect} topic=#{topic.inspect} name=#{name.inspect}>"
      end
    end
  end
end
