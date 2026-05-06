# frozen_string_literal: true

require "test_helper"

class Operaton::BpmnErrorTest < ActiveSupport::TestCase
  test "initializes with error_code and defaults" do
    error = Operaton::BpmnError.new(error_code: "INVOICE_NOT_FOUND")

    assert_equal "INVOICE_NOT_FOUND", error.error_code
    assert_equal "INVOICE_NOT_FOUND", error.message
    assert_equal({}, error.variables)
  end

  test "initializes with all attributes" do
    error = Operaton::BpmnError.new(
      error_code: "PAYMENT_FAILED",
      message: "Credit card declined",
      variables: { reason: "insufficient_funds", amount: 99.99 },
    )

    assert_equal "PAYMENT_FAILED", error.error_code
    assert_equal "Credit card declined", error.message
    assert_equal({ reason: "insufficient_funds", amount: 99.99 }, error.variables)
  end

  test "is a StandardError subclass" do
    error = Operaton::BpmnError.new(error_code: "TEST")
    assert_kind_of StandardError, error
  end

  test "is not an Operaton::Error subclass" do
    # BpmnError should NOT inherit from Operaton::Error which requires
    # type/message positional args — it's a completely different use case.
    error = Operaton::BpmnError.new(error_code: "TEST")
    refute_kind_of Operaton::Error, error
  end

  test "can be raised and rescued" do
    assert_raises(Operaton::BpmnError) do
      raise Operaton::BpmnError.new(
        error_code: "ORDER_CANCELLED",
        message: "Customer cancelled",
      )
    end
  end
end
