# frozen_string_literal: true

require "test_helper"

class Operaton::BpmnXmlTest < ActiveSupport::TestCase
  setup do
    @bpmn = Operaton::BpmnXml.new(file_fixture("sample.bpmn").open)
  end

  test "extracts process id" do
    assert_equal "OrderProcess", @bpmn.process_id
  end

  test "extracts process name" do
    assert_equal "Order Processing", @bpmn.process_name
  end

  test "extracts all unique topics sorted" do
    assert_equal %w[order_process payment warehouse], @bpmn.topics
  end

  test "extracts external tasks from service tasks" do
    tasks = @bpmn.external_tasks.select { |t| t.id == "ValidateOrder" }
    assert_equal 1, tasks.size

    task = tasks.first
    assert_equal "ValidateOrder", task.id
    assert_equal "order_process", task.topic
    assert_equal "Validate Order", task.name
  end

  test "extracts external tasks from send tasks" do
    tasks = @bpmn.external_tasks.select { |t| t.id == "SendConfirmation" }
    assert_equal 1, tasks.size

    task = tasks.first
    assert_equal "SendConfirmation", task.id
    assert_equal "order_process", task.topic
    assert_equal "Send Confirmation", task.name
  end

  test "extracts external tasks from message end events" do
    tasks = @bpmn.external_tasks.select { |t| t.id == "MessageEndEvent" }
    assert_equal 1, tasks.size

    task = tasks.first
    assert_equal "MessageEndEvent", task.id
    assert_equal "warehouse", task.topic
    assert_equal "Notify warehouse", task.name
  end

  test "task_ids_for_topic filters by topic" do
    ids = @bpmn.task_ids_for_topic("order_process")
    assert_includes ids, "ValidateOrder"
    assert_includes ids, "SendConfirmation"
    refute_includes ids, "ProcessPayment"
  end

  test "total external task count" do
    # 2 service tasks + 1 send task + 1 message end event = 4
    assert_equal 4, @bpmn.external_tasks.size
  end

  test "to_s returns process id" do
    assert_equal "OrderProcess", @bpmn.to_s
  end

  test "handles BPMN with no external tasks" do
    xml = <<~XML
      <?xml version="1.0" encoding="UTF-8"?>
      <bpmn:definitions xmlns:bpmn="http://www.omg.org/spec/BPMN/20100524/MODEL">
        <bpmn:process id="EmptyProcess" isExecutable="true">
          <bpmn:startEvent id="Start" />
        </bpmn:process>
      </bpmn:definitions>
    XML

    bpmn = Operaton::BpmnXml.new(xml)
    assert_equal "EmptyProcess", bpmn.process_id
    assert_empty bpmn.external_tasks
    assert_empty bpmn.topics
  end
end
