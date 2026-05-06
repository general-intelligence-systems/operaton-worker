# frozen_string_literal: true

require "test_helper"

class Operaton::TopicControllerTest < ActiveSupport::TestCase
  # Test the deserialization logic directly by instantiating a controller
  # and calling the private method.

  setup do
    @controller = Operaton::TopicController.new
  end

  test "deserializes String variables" do
    vars = { "invoiceId" => { "value" => "INV-123", "type" => "String" } }
    result = deserialize(vars)
    assert_equal({ "invoice_id" => "INV-123" }, result)
  end

  test "deserializes Boolean variables" do
    vars = { "isApproved" => { "value" => true, "type" => "Boolean" } }
    result = deserialize(vars)
    assert_equal({ "is_approved" => true }, result)
  end

  test "deserializes Integer/Long variables" do
    vars = { "retryCount" => { "value" => 3, "type" => "Long" } }
    result = deserialize(vars)
    assert_equal({ "retry_count" => 3 }, result)
  end

  test "deserializes Json variables with nested key transformation" do
    json_value = { "orderId" => "abc", "lineItems" => [{ "itemName" => "Widget" }] }.to_json
    vars = { "orderData" => { "value" => json_value, "type" => "Json" } }
    result = deserialize(vars)

    expected = { "order_id" => "abc", "line_items" => [{ "item_name" => "Widget" }] }
    assert_equal({ "order_data" => expected }, result)
  end

  test "transforms camelCase variable names to snake_case" do
    vars = {
      "processInstanceId" => { "value" => "pid-1", "type" => "String" },
      "customerName"      => { "value" => "Jane",  "type" => "String" },
    }
    result = deserialize(vars)
    assert_equal %w[customer_name process_instance_id], result.keys.sort
  end

  test "handles already-snake_case keys" do
    vars = { "simple" => { "value" => "val", "type" => "String" } }
    result = deserialize(vars)
    assert_equal({ "simple" => "val" }, result)
  end

  test "handles invalid JSON gracefully" do
    vars = { "badJson" => { "value" => "not valid json{{{", "type" => "Json" } }
    result = deserialize(vars)
    # Falls back to the raw string value
    assert_equal({ "bad_json" => "not valid json{{{" }, result)
  end

  private

  def deserialize(vars)
    @controller.send(:deserialize_variables, vars)
  end
end
