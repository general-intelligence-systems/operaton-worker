# frozen_string_literal: true

require "operaton/bpmn_xml"

module Operaton
  # Minitest assertion helpers for validating BPMN files against
  # Ruby handler implementations.
  #
  # Include in your test class:
  #
  #   class BpmnValidationTest < ActiveSupport::TestCase
  #     include Operaton::TestHelpers
  #
  #     test "all BPMN tasks have handlers" do
  #       bpmn = Operaton::BpmnXml.new(File.open("bpmn/order_process.bpmn"))
  #       assert_bpmn_topics(bpmn, %w[order_process payment])
  #       assert_bpmn_handlers_defined(bpmn)
  #     end
  #   end
  #
  module TestHelpers
    # Assert that the BPMN file defines exactly the expected set of topics.
    #
    # @param bpmn [Operaton::BpmnXml] parsed BPMN file
    # @param expected_topics [Array<String>] topic names you expect
    def assert_bpmn_topics(bpmn, expected_topics)
      actual = bpmn.topics.sort
      expected = expected_topics.sort
      assert_equal expected, actual,
        "BPMN topic mismatch in #{bpmn}.\n" \
        "  Expected: #{expected}\n" \
        "  Actual:   #{actual}"
    end

    # Assert that the BPMN file's process ID matches the expected value.
    #
    # @param bpmn [Operaton::BpmnXml] parsed BPMN file
    # @param expected_id [String] expected process definition key
    def assert_bpmn_process_id(bpmn, expected_id)
      assert_equal expected_id, bpmn.process_id,
        "Expected BPMN process ID #{expected_id.inspect}, got #{bpmn.process_id.inspect}"
    end

    # Assert that every external task in the BPMN file has a corresponding
    # OperatonJob subclass with a matching operaton_topic.
    #
    # @param bpmn [Operaton::BpmnXml] parsed BPMN file
    def assert_bpmn_handlers_defined(bpmn)
      registered = OperatonJob.descendants.filter_map(&:operaton_topic)

      missing = bpmn.topics.reject { |topic| registered.include?(topic) }

      assert missing.empty?,
        "Missing OperatonJob handler(s) for BPMN #{bpmn}:\n" \
        "  #{missing.map { |t| "No job with operaton_topic = #{t.inspect}" }.join("\n  ")}"
    end
  end
end
