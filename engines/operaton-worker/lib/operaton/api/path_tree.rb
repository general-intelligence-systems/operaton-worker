# frozen_string_literal: true

require "json"
require "pathname"

module Operaton
  module Api
    # A trie of valid Operaton REST API paths, built from the OpenAPI 3.0.2 JSON schema.
    #
    # Each leaf node stores the set of HTTP methods valid at that path.
    # Template segments like {id} become wildcard nodes that match any value.
    #
    # Example:
    #   tree = PathTree.load
    #   tree.match(["external-task", "fetchAndLock"], "POST")
    #   # => { valid: true, operation_id: "fetchAndLock", methods: ["post"] }
    #
    class PathTree
      SCHEMA_PATH = Pathname.new(File.expand_path("../../../data/operaton-rest-api.json", __dir__))

      Node = Struct.new(:children, :wildcard, :methods, :operation_ids, keyword_init: true) do
        def initialize(**)
          super
          self.children ||= {}
          self.methods ||= []
          self.operation_ids ||= {}
        end
      end

      attr_reader :root

      def initialize
        @root = Node.new
      end

      # Load the OpenAPI schema from data/ and build the tree.
      def self.load(schema_path: SCHEMA_PATH)
        tree = new
        tree.load_schema(schema_path)
        tree
      end

      # Parse the OpenAPI JSON file and insert its paths into the tree.
      def load_schema(path)
        doc = JSON.parse(File.read(path))
        return unless doc.is_a?(Hash)

        paths = doc["paths"]
        return unless paths.is_a?(Hash)

        paths.each do |path_template, methods_hash|
          next unless methods_hash.is_a?(Hash)

          segments = path_template.strip.split("/").reject(&:empty?)

          methods_hash.each do |method, operation|
            next unless %w[get post put delete patch head options].include?(method)
            operation_id = operation.is_a?(Hash) ? operation["operationId"] : nil
            insert(segments, method, operation_id)
          end
        end
      end

      # Insert a path (as array of segments) with an HTTP method into the trie.
      def insert(segments, method, operation_id = nil)
        node = @root
        segments.each do |segment|
          if segment.start_with?("{") && segment.end_with?("}")
            # Wildcard segment — matches any value
            node.wildcard ||= Node.new
            node = node.wildcard
          else
            node.children[segment] ||= Node.new
            node = node.children[segment]
          end
        end
        node.methods << method.downcase unless node.methods.include?(method.downcase)
        node.operation_ids[method.downcase] = operation_id if operation_id
      end

      # Match a concrete path (array of segments) against the trie.
      # Returns a result hash.
      def match(segments, method = nil)
        node = @root
        segments.each do |segment|
          if node.children.key?(segment)
            node = node.children[segment]
          elsif node.wildcard
            node = node.wildcard
          else
            return { valid: false, methods: [], operation_id: nil }
          end
        end

        if method
          method_down = method.downcase
          valid = node.methods.include?(method_down)
          { valid: valid, methods: node.methods, operation_id: node.operation_ids[method_down] }
        else
          { valid: node.methods.any?, methods: node.methods, operation_id: nil }
        end
      end
    end
  end
end
