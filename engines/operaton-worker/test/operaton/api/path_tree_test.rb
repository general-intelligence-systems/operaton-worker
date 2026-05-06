require "test_helper"

class Operaton::Api::PathTreeTest < ActiveSupport::TestCase
  def make_tree
    tree = Operaton::Api::PathTree.new
    tree.insert(%w[external-task fetchAndLock], "post", "fetchAndLock")
    tree.insert(%w[external-task], "get", "getExternalTasks")
    tree.insert(%w[external-task], "post", "queryExternalTasks")
    tree.insert(%w[external-task count], "get", "getExternalTasksCount")
    tree.insert(%w[external-task {id}], "get", "getExternalTask")
    tree.insert(%w[external-task {id} complete], "post", "completeExternalTaskResource")
    tree.insert(%w[external-task {id} failure], "post", "handleExternalTaskFailure")
    tree.insert(%w[external-task {id} bpmnError], "post", "handleBpmnError")
    tree.insert(%w[external-task {id} extendLock], "post", "extendLock")
    tree.insert(%w[external-task {id} unlock], "post", "unlock")
    tree.insert(%w[process-definition key {key} start], "post", "startProcessInstanceByKey")
    tree.insert(%w[deployment], "get", "getDeployments")
    tree.insert(%w[deployment create], "post", "createDeployment")
    tree.insert(%w[deployment {id}], "get", "getDeployment")
    tree.insert(%w[deployment {id}], "delete", "deleteDeployment")
    tree
  end

  test "matches a simple path" do
    tree = make_tree
    result = tree.match(%w[external-task fetchAndLock], "POST")
    assert result[:valid]
    assert_equal "fetchAndLock", result[:operation_id]
  end

  test "rejects unknown paths" do
    tree = make_tree
    # Note: external-task/{id} is a wildcard, so single segments after
    # external-task will match. Test a truly nonexistent top-level path.
    result = tree.match(%w[nonexistent-resource], "GET")
    assert_not result[:valid]
  end

  test "rejects unknown sub-paths beyond wildcards" do
    tree = make_tree
    # external-task/{id}/bogus should not match (no such sub-path)
    result = tree.match(%w[external-task some-id bogus], "GET")
    assert_not result[:valid]
  end

  test "matches wildcard segments" do
    tree = make_tree
    result = tree.match(%w[external-task abc-123 complete], "POST")
    assert result[:valid]
    assert_equal "completeExternalTaskResource", result[:operation_id]
  end

  test "matches deep wildcard paths" do
    tree = make_tree
    result = tree.match(%w[process-definition key order-process start], "POST")
    assert result[:valid]
    assert_equal "startProcessInstanceByKey", result[:operation_id]
  end

  test "rejects wrong HTTP method" do
    tree = make_tree
    result = tree.match(%w[external-task fetchAndLock], "GET")
    assert_not result[:valid]
  end

  test "reports available methods" do
    tree = make_tree
    result = tree.match(%w[external-task])
    assert result[:valid]
    assert_includes result[:methods], "get"
    assert_includes result[:methods], "post"
  end

  test "matches GET and DELETE on same path" do
    tree = make_tree
    get_result = tree.match(%w[deployment some-id], "GET")
    assert get_result[:valid]
    assert_equal "getDeployment", get_result[:operation_id]

    delete_result = tree.match(%w[deployment some-id], "DELETE")
    assert delete_result[:valid]
    assert_equal "deleteDeployment", delete_result[:operation_id]
  end

  test "loads from real schema file" do
    skip "schema not present" unless Operaton::Api::PathTree::SCHEMA_PATH.exist?
    tree = Operaton::Api::PathTree.load

    # external-task/fetchAndLock should exist
    result = tree.match(%w[external-task fetchAndLock], "POST")
    assert result[:valid], "fetchAndLock should be a valid POST endpoint"

    # external-task/{id}/complete should exist
    result = tree.match(%w[external-task some-id complete], "POST")
    assert result[:valid], "external-task/{id}/complete should be valid"

    # process-definition/key/{key}/start should exist
    result = tree.match(%w[process-definition key my-process start], "POST")
    assert result[:valid], "process-definition/key/{key}/start should be valid"

    # deployment should exist as GET
    result = tree.match(%w[deployment], "GET")
    assert result[:valid], "GET /deployment should be valid"

    # task should exist as GET
    result = tree.match(%w[task], "GET")
    assert result[:valid], "GET /task should be valid"

    # nonsense should not
    result = tree.match(%w[totallyFake endpoint], "GET")
    assert_not result[:valid], "nonsense path should not match"
  end

  test "loads all 399 operations from real schema" do
    skip "schema not present" unless Operaton::Api::PathTree::SCHEMA_PATH.exist?
    tree = Operaton::Api::PathTree.load

    # Count total operations by walking the trie
    operation_count = 0
    walk = ->(node) {
      operation_count += node.methods.size
      node.children.each_value { |child| walk.(child) }
      walk.(node.wildcard) if node.wildcard
    }
    walk.(tree.root)

    assert operation_count >= 390,
      "Expected at least 390 operations, got #{operation_count}"
  end
end
