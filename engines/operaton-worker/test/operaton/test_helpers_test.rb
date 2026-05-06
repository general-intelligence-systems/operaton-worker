# frozen_string_literal: true

require "test_helper"

class Operaton::TestHelpersTest < ActiveSupport::TestCase
  include Operaton::TestHelpers

  setup do
    @bpmn = Operaton::BpmnXml.new(file_fixture("sample.bpmn").open)
  end

  test "assert_bpmn_topics passes with correct topics" do
    assert_bpmn_topics(@bpmn, %w[order_process payment warehouse])
  end

  test "assert_bpmn_topics fails with wrong topics" do
    assert_raises(Minitest::Assertion) do
      assert_bpmn_topics(@bpmn, %w[wrong_topic])
    end
  end

  test "assert_bpmn_process_id passes with correct id" do
    assert_bpmn_process_id(@bpmn, "OrderProcess")
  end

  test "assert_bpmn_process_id fails with wrong id" do
    assert_raises(Minitest::Assertion) do
      assert_bpmn_process_id(@bpmn, "WrongProcess")
    end
  end

  test "assert_bpmn_handlers_defined fails when no matching job classes exist" do
    # The BPMN expects order_process, payment, warehouse — none of which
    # are registered by any OperatonJob subclass in the dummy app.
    registered = OperatonJob.descendants.filter_map(&:operaton_topic)
    bpmn_topics = @bpmn.topics

    # Ensure the test precondition holds: no overlap
    skip "Test jobs cover BPMN topics" if (bpmn_topics - registered).empty?

    assert_raises(Minitest::Assertion) do
      assert_bpmn_handlers_defined(@bpmn)
    end
  end

  test "assert_bpmn_handlers_defined passes when all job classes exist" do
    # Temporarily register job classes for all BPMN topics
    stubs = @bpmn.topics.map do |topic|
      # Only create a stub if not already registered
      unless OperatonJob.descendants.any? { |j| j.operaton_topic == topic }
        Class.new(OperatonJob) { self.operaton_topic = topic }
      end
    end.compact

    assert_bpmn_handlers_defined(@bpmn)
  end
end
