# frozen_string_literal: true

require "test_helper"

# Stub client that records method calls instead of making HTTP requests.
class StubOperatonClient
  attr_reader :calls

  def initialize
    @calls = []
  end

  def complete(task_id, variables)
    @calls << [:complete, task_id, variables]
  end

  def failure(task_id, message, retries:, retry_timeout:, error_details: nil)
    @calls << [:failure, task_id, message, { retries: retries, retry_timeout: retry_timeout, error_details: error_details }]
  end

  def bpmn_error(task_id, error_code, error_message: nil, variables: {})
    @calls << [:bpmn_error, task_id, error_code, { error_message: error_message, variables: variables }]
  end
end

# Base class that injects a stub client.
class StubBaseJob < OperatonJob
  cattr_accessor :stub_client

  private

  def operaton_client
    self.class.stub_client
  end
end

# A successful job that sets result variables.
class SuccessfulTestJob < StubBaseJob
  self.operaton_topic = "test_success"

  def execute
    self.result_variables = { outcome: "done" }
  end
end

# A job that raises a BpmnError (business error).
class BpmnErrorTestJob < StubBaseJob
  self.operaton_topic = "test_bpmn_error"

  def execute
    raise Operaton::BpmnError.new(
      error_code: "INVOICE_NOT_FOUND",
      message: "No such invoice",
      variables: { reason: "not_found" },
    )
  end
end

# A job that raises a technical error.
class TechnicalErrorTestJob < StubBaseJob
  self.operaton_topic = "test_technical_error"

  def execute
    raise RuntimeError, "Database connection lost"
  end
end

class OperatonJobTest < ActiveSupport::TestCase
  setup do
    @stub_client = StubOperatonClient.new
    StubBaseJob.stub_client = @stub_client
  end

  test "successful job calls complete with result variables" do
    SuccessfulTestJob.perform_now(external_task_id: "task-1", process_variables: { "foo" => "bar" })

    assert_equal 1, @stub_client.calls.size
    call = @stub_client.calls.first
    assert_equal :complete, call[0]
    assert_equal "task-1", call[1]
    assert_equal({ outcome: "done" }, call[2])
  end

  test "BpmnError routes to bpmn_error instead of failure" do
    assert_raises(Operaton::BpmnError) do
      BpmnErrorTestJob.perform_now(external_task_id: "task-2", process_variables: {})
    end

    # Should have called bpmn_error, not failure
    bpmn_calls = @stub_client.calls.select { |c| c[0] == :bpmn_error }
    failure_calls = @stub_client.calls.select { |c| c[0] == :failure }

    assert_equal 1, bpmn_calls.size
    assert_equal 0, failure_calls.size

    call = bpmn_calls.first
    assert_equal "task-2", call[1]
    assert_equal "INVOICE_NOT_FOUND", call[2]
    assert_equal "No such invoice", call[3][:error_message]
    assert_equal({ reason: "not_found" }, call[3][:variables])
  end

  test "technical error routes to failure with error details" do
    assert_raises(RuntimeError) do
      TechnicalErrorTestJob.perform_now(external_task_id: "task-3", process_variables: { "invoice_id" => "123" })
    end

    # Should have called failure, not bpmn_error
    bpmn_calls = @stub_client.calls.select { |c| c[0] == :bpmn_error }
    failure_calls = @stub_client.calls.select { |c| c[0] == :failure }

    assert_equal 0, bpmn_calls.size
    assert_equal 1, failure_calls.size

    call = failure_calls.first
    assert_equal "task-3", call[1]
    assert_includes call[2], "RuntimeError"
    assert_includes call[2], "Database connection lost"

    # error_details should include the input variables
    details = call[3][:error_details]
    assert_includes details, "invoice_id"
  end

  test "job without external_task_id skips completion" do
    SuccessfulTestJob.perform_now(external_task_id: nil, process_variables: {})

    assert_empty @stub_client.calls
  end
end
