# frozen_string_literal: true

module Operaton
  # Base error class for the Operaton client.
  #
  # All API errors carry the HTTP status code and the error type/message
  # from the Operaton REST API's standard error response format:
  #
  #   { "type": "RestException", "message": "Human-readable description" }
  #
  class Error < StandardError
    attr_reader :type, :status

    def initialize(type, message, status: nil)
      @type   = type
      @status = status
      super(message)
    end

    def to_s
      parts = []
      parts << "#{status}" if status
      parts << type if type
      parts << super
      parts.join(" — ")
    end
  end

  # Raised when the Operaton REST API returns a non-2xx, non-retryable response.
  class ApiError < Error; end

  # Raised when a Chain path doesn't match any endpoint in the PathTree.
  class InvalidEndpointError < Error; end

  # Raised in a worker's #execute to trigger a BPMN error boundary event
  # instead of creating an incident.
  #
  # Technical failures (bugs, timeouts) should remain as ordinary exceptions —
  # they become Operaton incidents via the /failure endpoint. BpmnError is for
  # *business-level* errors that the BPMN process is designed to catch with
  # an error boundary event.
  #
  #   class ProcessInvoiceJob < OperatonJob
  #     def execute
  #       invoice = find_invoice(process_variables["invoiceId"])
  #       raise Operaton::BpmnError.new(
  #         error_code: "INVOICE_NOT_FOUND",
  #         message:    "No invoice with ID #{process_variables['invoiceId']}",
  #         variables:  { reason: "not_found" }
  #       ) unless invoice
  #
  #       self.result_variables = { approved: true }
  #     end
  #   end
  #
  class BpmnError < StandardError
    # The error code that the BPMN process matches in its error boundary event
    # definition (e.g. "INVOICE_NOT_FOUND").
    attr_reader :error_code

    # Optional process variables to pass along with the BPMN error.
    attr_reader :variables

    def initialize(error_code:, message: nil, variables: {})
      @error_code = error_code
      @variables  = variables
      super(message || error_code)
    end
  end
end
