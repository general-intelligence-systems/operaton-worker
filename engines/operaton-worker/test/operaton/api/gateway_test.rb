require "test_helper"

class Operaton::Api::GatewayTest < ActiveSupport::TestCase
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

  def setup
    tree = Operaton::Api::PathTree.new
    tree.insert(%w[external-task fetchAndLock], "post", "fetchAndLock")
    tree.insert(%w[external-task], "get", "getExternalTasks")
    tree.insert(%w[external-task {id} complete], "post", "completeExternalTaskResource")
    tree.insert(%w[process-definition key {key} start], "post", "startProcessInstanceByKey")
    tree.insert(%w[deployment], "get", "getDeployments")
    tree.insert(%w[deployment create], "post", "createDeployment")
    tree.insert(%w[deployment {id}], "delete", "deleteDeployment")
    Operaton::Api.instance_variable_set(:@path_tree, tree)
  end

  def teardown
    Operaton::Api.reset!
  end

  test "POST /external-task/fetchAndLock" do
    client = StubClient.new
    gw = Operaton::Api::Gateway.new(client)
    gw.external_task.fetchAndLock.post(workerId: "w1", maxTasks: 10)
    assert_equal :post, client.calls.last[0]
    assert_equal "/external-task/fetchAndLock", client.calls.last[1]
    assert_equal({ workerId: "w1", maxTasks: 10 }, client.calls.last[2])
  end

  test "POST /external-task/{id}/complete" do
    client = StubClient.new
    gw = Operaton::Api::Gateway.new(client)
    gw.external_task("task-abc").complete.post(workerId: "w1")
    assert_equal :post, client.calls.last[0]
    assert_equal "/external-task/task-abc/complete", client.calls.last[1]
  end

  test "GET /external-task with query params" do
    client = StubClient.new
    gw = Operaton::Api::Gateway.new(client)
    gw.external_task.get(topicName: "invoice")
    call = client.calls.last
    assert_equal :get, call[0]
    assert_includes call[1], "/external-task?"
    assert_includes call[1], "topicName=invoice"
  end

  test "POST /process-definition/key/{key}/start" do
    client = StubClient.new
    gw = Operaton::Api::Gateway.new(client)
    gw.process_definition.key("order-process").start.post(variables: {})
    assert_equal :post, client.calls.last[0]
    assert_equal "/process-definition/key/order-process/start", client.calls.last[1]
  end

  test "DELETE /deployment/{id}" do
    client = StubClient.new
    gw = Operaton::Api::Gateway.new(client)
    gw.deployment("dep-123").delete
    assert_equal :delete, client.calls.last[0]
    assert_equal "/deployment/dep-123", client.calls.last[1]
  end

  test "raises InvalidEndpointError for unknown path" do
    client = StubClient.new
    gw = Operaton::Api::Gateway.new(client)
    assert_raises(Operaton::InvalidEndpointError) do
      gw.totally.bogus.endpoint.get
    end
  end

  test "raises InvalidEndpointError for wrong method" do
    client = StubClient.new
    gw = Operaton::Api::Gateway.new(client)
    assert_raises(Operaton::InvalidEndpointError) do
      gw.external_task.fetchAndLock.get
    end
  end

  test "each gateway method call starts a fresh chain" do
    client = StubClient.new
    gw = Operaton::Api::Gateway.new(client)
    gw.external_task.fetchAndLock.post(workerId: "w1", maxTasks: 1)
    gw.deployment.get
    assert_equal 2, client.calls.length
    assert_equal "/external-task/fetchAndLock", client.calls[0][1]
    assert_equal "/deployment", client.calls[1][1]
  end

  test "inspect returns readable representation" do
    client = StubClient.new
    gw = Operaton::Api::Gateway.new(client)
    assert_equal "#<Operaton::Api::Gateway>", gw.inspect
  end
end
