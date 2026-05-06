# frozen_string_literal: true

require "console"

# Base class for jobs triggered by Operaton external tasks.
#
# Subclasses declare their topic and implement #execute:
#
#   class ProcessInvoiceJob < OperatonJob
#     self.operaton_topic = "process_invoice"
#
#     def execute
#       invoice = process_variables["invoice_id"]
#       # ... do work ...
#       self.result_variables = { approved: true }
#     end
#   end
#
# Error handling:
#   - Operaton::BpmnError  → reports BPMN error (triggers error boundary events)
#   - Any other exception  → reports failure (creates incident in Operaton)
#
# Lifecycle:
#   1. ExternalTaskService fetches a task and calls perform_later
#   2. ActiveJob deserializes and runs #perform
#   3. after_perform calls Operaton /complete with result_variables
#   4. On BpmnError, calls Operaton /bpmnError with error_code + variables
#   5. On any other error, calls Operaton /failure with message + backtrace
#
class OperatonJob < ApplicationJob
  class_attribute :operaton_topic

  # Set by ExternalTaskService when enqueuing
  attr_accessor :external_task_id, :process_variables, :result_variables

  after_perform :complete_external_task

  # ActiveJob's rescue_from matches handlers last-defined-first, so we
  # define StandardError first (fallback) and BpmnError second (checked first).

  # Fallback: all other errors route to /failure — creates an incident in Operaton.
  rescue_from(StandardError) do |exception|
    fail_external_task(exception)
    raise # re-raise so ActiveJob sees the failure too
  end

  # Business errors route to /bpmnError — triggers error boundary events.
  # Defined after StandardError so it takes priority in rescue_from lookup.
  rescue_from(Operaton::BpmnError) do |exception|
    report_bpmn_error(exception)
    raise # re-raise so ActiveJob sees the failure too
  end

  # Subclasses receive these as keyword args from perform_later
  def perform(external_task_id:, process_variables: {})
    @external_task_id  = external_task_id
    @process_variables = process_variables
    @result_variables  = {}

    execute
  end

  # Override this in subclasses instead of #perform
  def execute
    raise NotImplementedError, "#{self.class.name} must implement #execute"
  end

  private

  def operaton_client
    @operaton_client ||= Operaton::Client.new
  end

  def complete_external_task
    return unless external_task_id

    operaton_client.complete(external_task_id, result_variables || {})
    Console.info(self, "Completed task", task_id: external_task_id)
  rescue => error
    Console.error(self, "Failed to complete task", task_id: external_task_id, error: error)
  end

  # Report a BPMN error — triggers an error boundary event in the process.
  def report_bpmn_error(exception)
    return unless external_task_id

    operaton_client.bpmn_error(
      external_task_id,
      exception.error_code,
      error_message: exception.message,
      variables: exception.variables,
    )
    Console.info(self, "Reported BPMN error for task",
      task_id: external_task_id, error_code: exception.error_code)
  rescue => error
    Console.error(self, "Failed to report BPMN error",
      task_id: external_task_id, error: error)
  end

  # Report a technical failure — creates an incident in Operaton.
  # Includes cleaned backtrace and input variables for debugging in Cockpit.
  def fail_external_task(exception)
    return unless external_task_id

    error_details = build_error_details(exception)
    operaton_client.failure(
      external_task_id,
      "#{exception.class}: #{exception.message}",
      error_details: error_details,
      retries: 0,
      retry_timeout: 10_000,
    )
    Console.error(self, "Reported failure for task", task_id: external_task_id, error: exception)
  rescue => error
    Console.error(self, "Failed to report failure", task_id: external_task_id, error: error)
  end

  # Build a detailed error string for the Operaton incident, including
  # the input variables and a cleaned backtrace.
  def build_error_details(exception)
    parts = []
    parts << "Input variables: #{process_variables.inspect}" if process_variables.present?
    parts << ""
    parts << "#{exception.class}: #{exception.message}"
    parts << "" if exception.backtrace
    parts.concat(clean_backtrace(exception)) if exception.backtrace
    parts.join("\n")
  end

  # Filter out framework noise from backtraces sent to Operaton.
  def clean_backtrace(exception)
    cleaner = ActiveSupport::BacktraceCleaner.new
    cleaner.add_silencer { |line| line.include?("/gems/") }
    cleaner.clean(exception.backtrace)
  end
end
