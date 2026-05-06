require "test_helper"

class Operaton::Api::ChainTest < ActiveSupport::TestCase
  # Stub client that records calls instead of making HTTP requests.
  StubClient = Struct.new(:calls) do
    def initialize
      super([])
    end

    def get(path)
      calls << [:get, path]
      { "stub" => true }
    end

    def post(path, body = {})
      calls << [:post, path, body]
      { "stub" => true }
    end

    def put(path, body = {})
      calls << [:put, path, body]
      { "stub" => true }
    end

    def delete(path)
      calls << [:delete, path]
      { "stub" => true }
    end
  end

  def make_tree
    tree = Operaton::Api::PathTree.new
    tree.insert(%w[external-task fetchAndLock], "post", "fetchAndLock")
    tree.insert(%w[external-task], "get", "getExternalTasks")
    tree.insert(%w[external-task count], "get", "getExternalTasksCount")
    tree.insert(%w[external-task {id}], "get", "getExternalTask")
    tree.insert(%w[external-task {id} complete], "post", "completeExternalTaskResource")
    tree.insert(%w[external-task {id} failure], "post", "handleExternalTaskFailure")
    tree.insert(%w[external-task {id} bpmnError], "post", "handleBpmnError")
    tree.insert(%w[external-task {id} extendLock], "post", "extendLock")
    tree.insert(%w[external-task {id} unlock], "post", "unlock")
    tree.insert(%w[process-definition key {key} start], "post", "startProcessInstanceByKey")
    tree.insert(%w[process-definition key {key} tenant-id {tenant-id} start], "post", "startProcessInstanceByKeyAndTenantId")
    tree.insert(%w[deployment], "get", "getDeployments")
    tree.insert(%w[deployment create], "post", "createDeployment")
    tree.insert(%w[deployment {id}], "get", "getDeployment")
    tree.insert(%w[deployment {id}], "delete", "deleteDeployment")
    tree.insert(%w[task], "get", "getTasks")
    tree.insert(%w[task {id} claim], "post", "claim")
    tree.insert(%w[task {id} complete], "post", "complete")
    tree
  end

  def make_chain(client = nil)
    client ||= StubClient.new
    tree = make_tree
    Operaton::Api.instance_variable_set(:@path_tree, tree)
    chain = Operaton::Api::Chain.new(client: client, path_tree: tree)
    [chain, client]
  end

  # -- Path building ---------------------------------------------------

  test "builds correct path segments for simple chain" do
    chain, _ = make_chain
    chain.external_task.fetchAndLock
    assert_equal %w[external-task fetchAndLock], chain.path_segments
  end

  test "converts underscores to hyphens in path segments" do
    chain, _ = make_chain
    chain.external_task.count
    assert_equal %w[external-task count], chain.path_segments
  end

  test "passes camelCase through unchanged" do
    chain, _ = make_chain
    chain.external_task.fetchAndLock
    assert_equal %w[external-task fetchAndLock], chain.path_segments
  end

  test "builds path segments with arguments" do
    chain, _ = make_chain
    chain.external_task("task-123").complete
    assert_equal %w[external-task task-123 complete], chain.path_segments
  end

  test "builds path for process-definition/key/{key}/start" do
    chain, _ = make_chain
    chain.process_definition.key("order-process").start
    assert_equal %w[process-definition key order-process start], chain.path_segments
  end

  test "builds deeply nested path with tenant-id" do
    chain, _ = make_chain
    chain.process_definition.key("my-process").tenant_id("tenant-1").start
    assert_equal %w[process-definition key my-process tenant-id tenant-1 start], chain.path_segments
  end

  test "to_s returns URL-encoded path" do
    chain, _ = make_chain
    chain.external_task("task 123").complete
    assert_equal "/external-task/task%20123/complete", chain.to_s
  end

  # -- HTTP dispatch ---------------------------------------------------

  test "POST /external-task/fetchAndLock with body" do
    chain, client = make_chain
    chain.external_task.fetchAndLock.post(workerId: "w1", maxTasks: 10)
    assert_equal :post, client.calls.last[0]
    assert_equal "/external-task/fetchAndLock", client.calls.last[1]
    assert_equal({ workerId: "w1", maxTasks: 10 }, client.calls.last[2])
  end

  test "POST /external-task/{id}/complete with body" do
    chain, client = make_chain
    chain.external_task("task-123").complete.post(workerId: "w1", variables: {})
    assert_equal :post, client.calls.last[0]
    assert_equal "/external-task/task-123/complete", client.calls.last[1]
    assert_equal({ workerId: "w1", variables: {} }, client.calls.last[2])
  end

  test "GET /external-task with query params" do
    chain, client = make_chain
    chain.external_task.get(topicName: "invoice", maxResults: 10)
    call = client.calls.last
    assert_equal :get, call[0]
    assert_includes call[1], "/external-task?"
    assert_includes call[1], "topicName=invoice"
    assert_includes call[1], "maxResults=10"
  end

  test "GET /external-task/{id}" do
    chain, client = make_chain
    chain.external_task("task-abc").get
    assert_equal :get, client.calls.last[0]
    assert_equal "/external-task/task-abc", client.calls.last[1]
  end

  test "GET /deployment with query params" do
    chain, client = make_chain
    chain.deployment.get(firstResult: 0, maxResults: 5)
    call = client.calls.last
    assert_equal :get, call[0]
    assert_includes call[1], "/deployment?"
    assert_includes call[1], "firstResult=0"
    assert_includes call[1], "maxResults=5"
  end

  test "DELETE /deployment/{id}" do
    chain, client = make_chain
    chain.deployment("dep-123").delete
    assert_equal :delete, client.calls.last[0]
    assert_equal "/deployment/dep-123", client.calls.last[1]
  end

  # -- Validation errors -----------------------------------------------

  test "raises InvalidEndpointError for unknown path" do
    chain, _ = make_chain
    chain.totally.bogus.endpoint
    assert_raises(Operaton::InvalidEndpointError) { chain.get }
  end

  test "raises InvalidEndpointError for wrong HTTP method" do
    chain, _ = make_chain
    chain.external_task.fetchAndLock
    error = assert_raises(Operaton::InvalidEndpointError) { chain.get }
    assert_includes error.message, "not allowed"
    assert_includes error.message, "POST"
  end

  test "InvalidEndpointError for unknown path says INVALID_ENDPOINT" do
    chain, _ = make_chain
    chain.nonexistent.path
    error = assert_raises(Operaton::InvalidEndpointError) { chain.get }
    assert_equal "INVALID_ENDPOINT", error.type
  end

  test "InvalidEndpointError for wrong method says METHOD_NOT_ALLOWED" do
    chain, _ = make_chain
    chain.external_task.fetchAndLock
    error = assert_raises(Operaton::InvalidEndpointError) { chain.get }
    assert_equal "METHOD_NOT_ALLOWED", error.type
  end
end
