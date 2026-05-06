# frozen_string_literal: true

require "operaton/api/path_tree"
require "operaton/api/chain"

module Operaton
  # Runtime-generated Operaton REST API built from the official OpenAPI schema.
  #
  # Loads the OpenAPI 3.0.2 JSON file from data/operaton-rest-api.json at
  # require-time and builds a PathTree trie of all valid endpoints. API calls
  # are constructed via method chains, validated against the tree, and
  # terminated by .get(), .post(), .put(), or .delete().
  #
  # Usage:
  #   client.api.external_task.fetchAndLock.post(workerId: "w1", maxTasks: 10, topics: [...])
  #   client.api.external_task("task-123").complete.post(workerId: "w1")
  #   client.api.process_definition.key("order-process").start.post(variables: {})
  #   client.api.deployment.get(firstResult: 0, maxResults: 10)
  #
  module Api
    # The shared PathTree instance, loaded once from the bundled schema.
    def self.path_tree
      @path_tree ||= PathTree.load
    end

    # Reset the cached path tree (useful for testing or reloading schemas).
    def self.reset!
      @path_tree = nil
    end

    # Gateway produces Chain instances bound to a specific Client.
    # Each call to a method on the Gateway starts a new chain.
    class Gateway
      def initialize(client)
        @client = client
      end

      # Start a fresh chain. Every method call on the gateway creates
      # a new chain so chains are never reused.
      def chain
        Chain.new(client: @client, path_tree: Api.path_tree)
      end

      # Forward all unknown methods to a fresh chain, starting the path.
      def method_missing(name, *args, &block)
        if name.start_with?("to_")
          super
        else
          chain.__send__(name, *args, &block)
        end
      end

      def respond_to_missing?(name, include_private = false)
        !name.start_with?("to_") || super
      end

      def inspect
        "#<Operaton::Api::Gateway>"
      end
    end
  end
end
