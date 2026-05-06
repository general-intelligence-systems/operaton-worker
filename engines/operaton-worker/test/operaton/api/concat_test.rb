# frozen_string_literal: true

require "test_helper"
require "string_builder"
require "operaton/api/concat"

class Operaton::Api::ConcatTest < ActiveSupport::TestCase
  test "converts bare methods to path segments" do
    sb = StringBuilder.new
    sb.external_task.fetchAndLock
    segments = Operaton::Api::Concat.call(sb)
    assert_equal %w[external-task fetchAndLock], segments
  end

  test "converts underscores to hyphens" do
    sb = StringBuilder.new
    sb.process_definition.key
    segments = Operaton::Api::Concat.call(sb)
    assert_equal %w[process-definition key], segments
  end

  test "converts methods with args to segment + arg" do
    sb = StringBuilder.new
    sb.external_task("task-123").complete
    segments = Operaton::Api::Concat.call(sb)
    assert_equal %w[external-task task-123 complete], segments
  end

  test "handles deep paths with args" do
    sb = StringBuilder.new
    sb.process_definition.key("order-process").start
    segments = Operaton::Api::Concat.call(sb)
    assert_equal %w[process-definition key order-process start], segments
  end

  test "ignores kwargs in segments" do
    sb = StringBuilder.new
    sb.external_task.fetchAndLock
    segments = Operaton::Api::Concat.call(sb)
    assert_equal %w[external-task fetchAndLock], segments
  end

  test "handles camelCase segments unchanged" do
    sb = StringBuilder.new
    sb.fetchAndLock
    segments = Operaton::Api::Concat.call(sb)
    assert_equal %w[fetchAndLock], segments
  end
end
