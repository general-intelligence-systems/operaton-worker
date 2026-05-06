# frozen_string_literal: true

require "test_helper"
require "operaton/schema"

class Operaton::SchemaTest < ActiveSupport::TestCase
  setup do
    Operaton::Schema.reset!
  end

  test "loads the raw schema" do
    assert_kind_of Hash, Operaton::Schema.raw_schema
    assert_kind_of Hash, Operaton::Schema.raw_schema.dig("components", "schemas")
  end

  test "has a schemer instance" do
    assert_respond_to Operaton::Schema.schemer, :valid?
  end

  test "lists all definitions sorted" do
    defs = Operaton::Schema.list_definitions
    assert_kind_of Array, defs
    assert_includes defs, "ExternalTaskDto"
    assert_includes defs, "ProcessDefinitionDto"
    assert_includes defs, "ProcessInstanceDto"
    assert_equal defs, defs.sort
  end

  test "returns a Class that subclasses Definition" do
    klass = Operaton::Schema["ExternalTaskDto"]
    assert_kind_of Class, klass
    assert klass < Operaton::Schema::Definition
  end

  test "caches definition classes" do
    a = Operaton::Schema["ExternalTaskDto"]
    b = Operaton::Schema["ExternalTaskDto"]
    assert_equal a.object_id, b.object_id
  end

  test "raises for unknown definitions" do
    assert_raises(RuntimeError) { Operaton::Schema["ThisDoesNotExist999"] }
  end

  test "has schema_properties listing camelCase keys" do
    klass = Operaton::Schema["ExternalTaskDto"]
    assert_includes klass.schema_properties, "workerId"
    assert_includes klass.schema_properties, "topicName"
    assert_includes klass.schema_properties, "retries"
  end

  test "has a definition_name" do
    assert_equal "ExternalTaskDto", Operaton::Schema["ExternalTaskDto"].definition_name
  end

  test "creates instances from snake_case keys" do
    task = Operaton::Schema["ExternalTaskDto"].new(
      worker_id: "w1",
      topic_name: "invoices",
      retries: 3
    )
    assert_equal "w1", task.worker_id
    assert_equal "invoices", task.topic_name
    assert_equal 3, task.retries
  end

  test "creates instances from camelCase string keys" do
    task = Operaton::Schema["ExternalTaskDto"].new(
      "workerId" => "w1",
      "topicName" => "invoices"
    )
    assert_equal "w1", task.worker_id
    assert_equal "invoices", task.topic_name
  end

  test "creates instances from camelCase symbol keys" do
    task = Operaton::Schema["ExternalTaskDto"].new(
      workerId: "w1",
      topicName: "invoices"
    )
    assert_equal "w1", task.worker_id
    assert_equal "invoices", task.topic_name
  end

  test "ignores unknown properties" do
    task = Operaton::Schema["ExternalTaskDto"].new(bogus: "ignored", worker_id: "w1")
    assert_equal "w1", task.worker_id
    refute_includes task.to_h.keys, "bogus"
  end

  test "returns camelCase string keys in to_h" do
    task = Operaton::Schema["ExternalTaskDto"].new(worker_id: "w1", topic_name: "invoices")
    h = task.to_h
    assert_kind_of Hash, h
    assert_equal "w1", h["workerId"]
    assert_equal "invoices", h["topicName"]
  end

  test "validates correct data" do
    task = Operaton::Schema["ExternalTaskDto"].new(worker_id: "w1")
    assert task.valid?
  end

  test "valid! returns true for correct data" do
    task = Operaton::Schema["ExternalTaskDto"].new(worker_id: "w1")
    assert task.valid!
  end

  test "detects required field violations" do
    dto = Operaton::Schema["FetchExternalTasksDto"].new
    refute dto.valid?
  end

  test "valid! raises ValidationError for invalid data" do
    dto = Operaton::Schema["FetchExternalTasksDto"].new
    assert_raises(Operaton::Schema::ValidationError) { dto.valid! }
  end

  test "resolves allOf properties from ProcessInstanceDto" do
    klass = Operaton::Schema["ProcessInstanceDto"]
    assert_includes klass.schema_properties, "id"
    assert_includes klass.schema_properties, "definitionId"
    assert_includes klass.schema_properties, "businessKey"
    assert_includes klass.schema_properties, "links" # from LinkableDto
  end

  test "resolves allOf properties from CompleteExternalTaskDto" do
    klass = Operaton::Schema["CompleteExternalTaskDto"]
    assert_includes klass.schema_properties, "variables"
    assert_includes klass.schema_properties, "localVariables"
    assert_includes klass.schema_properties, "workerId" # from HandleExternalTaskDto
  end

  test "creates allOf instances with snake_case keys" do
    pi = Operaton::Schema["ProcessInstanceDto"].new(
      id: "pi-123",
      definition_id: "def-456",
      business_key: "ORDER-789",
      suspended: false
    )
    assert_equal "pi-123", pi.id
    assert_equal "def-456", pi.definition_id
    assert_equal "ORDER-789", pi.business_key
  end

  test "considers two definitions equal when data matches" do
    a = Operaton::Schema["ExternalTaskDto"].new(worker_id: "w1")
    b = Operaton::Schema["ExternalTaskDto"].new(worker_id: "w1")
    assert_equal a, b
  end

  test "considers two definitions unequal when data differs" do
    a = Operaton::Schema["ExternalTaskDto"].new(worker_id: "w1")
    b = Operaton::Schema["ExternalTaskDto"].new(worker_id: "w2")
    refute_equal a, b
  end

  test "has a useful inspect" do
    task = Operaton::Schema["ExternalTaskDto"].new(worker_id: "w1")
    assert_includes task.inspect, "ExternalTaskDto"
    assert_includes task.inspect, "workerId"
  end

  test "can instantiate every definition without error" do
    Operaton::Schema.list_definitions.each do |name|
      klass = Operaton::Schema[name]
      instance = klass.new
      assert_kind_of Operaton::Schema::Definition, instance
    end
  end
end
