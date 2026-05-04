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
#       invoice = process_variables["invoiceId"]
#       # ... do work ...
#       self.result_variables = { approved: true }
#     end
#   end
#
# Lifecycle:
#   1. ExternalTaskService fetches a task and calls perform_later
#   2. ActiveJob deserializes and runs #perform
#   3. after_perform calls Operaton /complete with result_variables
#   4. On error, rescue_from calls Operaton /failure
#
class OperatonJob < ApplicationJob
  class_attribute :operaton_topic

  # Set by ExternalTaskService when enqueuing
  attr_accessor :external_task_id, :process_variables, :result_variables

  after_perform :complete_external_task

  rescue_from(StandardError) do |exception|
    fail_external_task(exception)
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

  def fail_external_task(exception)
    return unless external_task_id

    operaton_client.failure(
      external_task_id,
      "#{exception.class}: #{exception.message}",
      retries: 0,
      retry_timeout: 10_000,
    )
    Console.error(self, "Reported failure for task", task_id: external_task_id, error: exception)
  rescue => error
    Console.error(self, "Failed to report failure", task_id: external_task_id, error: error)
  end
end
