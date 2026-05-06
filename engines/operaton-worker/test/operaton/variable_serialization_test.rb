# frozen_string_literal: true

require "test_helper"

class Operaton::VariableSerializationTest < ActiveSupport::TestCase
  setup do
    @client = Operaton::Client.new(
      engine_url: "http://localhost:8080/engine-rest",
      worker_id: "test-worker",
    )
  end

  test "serializes string values" do
    result = serialize(name: "hello")
    assert_equal({ "name" => { "value" => "hello", "type" => "String" } }, result)
  end

  test "serializes boolean values" do
    result = serialize(approved: true, rejected: false)
    assert_equal "Boolean", result["approved"]["type"]
    assert_equal true, result["approved"]["value"]
    assert_equal "Boolean", result["rejected"]["type"]
    assert_equal false, result["rejected"]["value"]
  end

  test "serializes integer values as Long" do
    result = serialize(count: 42)
    assert_equal({ "count" => { "value" => 42, "type" => "Long" } }, result)
  end

  test "serializes float values as Double" do
    result = serialize(amount: 99.95)
    assert_equal({ "amount" => { "value" => 99.95, "type" => "Double" } }, result)
  end

  test "serializes Hash values as Json string" do
    result = serialize(metadata: { order_id: "abc", line_items: 3 })
    assert_equal "Json", result["metadata"]["type"]

    parsed = JSON.parse(result["metadata"]["value"])
    assert_equal({ "orderId" => "abc", "lineItems" => 3 }, parsed)
  end

  test "serializes Array values as Json string" do
    result = serialize(tags: ["urgent", "vip"])
    assert_equal "Json", result["tags"]["type"]

    parsed = JSON.parse(result["tags"]["value"])
    assert_equal ["urgent", "vip"], parsed
  end

  test "serializes nested Hash inside Array with camelCase keys" do
    result = serialize(items: [{ item_name: "Widget", unit_price: 10.5 }])
    assert_equal "Json", result["items"]["type"]

    parsed = JSON.parse(result["items"]["value"])
    assert_equal [{ "itemName" => "Widget", "unitPrice" => 10.5 }], parsed
  end

  test "transforms top-level keys from snake_case to camelCase" do
    result = serialize(invoice_id: "123", order_total: 50.0)
    assert_includes result.keys, "invoiceId"
    assert_includes result.keys, "orderTotal"
    refute_includes result.keys, "invoice_id"
    refute_includes result.keys, "order_total"
  end

  test "handles symbol and string keys" do
    result_sym = serialize(my_var: "a")
    result_str = serialize("my_var" => "a")
    assert_equal result_sym, result_str
  end

  test "serializes non-standard types as String via to_s" do
    result = serialize(timestamp: Time.new(2024, 1, 15, 12, 0, 0, "+00:00"))
    assert_equal "String", result["timestamp"]["type"]
    assert_kind_of String, result["timestamp"]["value"]
  end

  private

  def serialize(hash)
    @client.send(:serialize_variables, hash)
  end
end
