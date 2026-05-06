# frozen_string_literal: true

require "erb"

module Operaton
  module Api
    # Builds Operaton REST API paths via method chaining, validated against
    # the PathTree, and terminated by .get(), .post(), .put(), or .delete()
    # which fire the HTTP request.
    #
    # Inherits from BasicObject so that method names like `send`, `delete`,
    # `signal`, `format`, etc. are not defined and fall through to
    # method_missing, where they get recorded as URL path segments.
    #
    # Operaton paths use kebab-case (e.g., /external-task, /process-definition).
    # Since Ruby methods can't contain hyphens, underscores in method names
    # are converted to hyphens: external_task -> external-task.
    # CamelCase segments like fetchAndLock pass through unchanged.
    #
    # Usage:
    #   chain = Chain.new(client: client, path_tree: tree)
    #   chain.external_task.fetchAndLock.post(workerId: "w1", maxTasks: 10, topics: [...])
    #   chain.external_task("task-123").complete.post(workerId: "w1")
    #   chain.process_definition.key("order-process").start.post(variables: {})
    #   chain.deployment.get(firstResult: 0, maxResults: 10)
    #
    class Chain < ::BasicObject
      def initialize(client:, path_tree:)
        @client    = client
        @path_tree = path_tree
        @buffer    = []
      end

      # -- Terminal HTTP methods -----------------------------------------

      def get(**kwargs)
        _execute("GET", query: kwargs)
      end

      def post(body = nil, **kwargs)
        _execute("POST", body: body || kwargs)
      end

      def put(body = nil, **kwargs)
        _execute("PUT", body: body || kwargs)
      end

      def delete(**kwargs)
        _execute("DELETE", query: kwargs)
      end

      # -- Chain inspection ----------------------------------------------

      def to_s
        "/" + _build_segments.map { |s| _encode(s) }.join("/")
      end

      def inspect
        "#<Operaton::Api::Chain path=#{to_s}>"
      end

      def path_segments
        _build_segments
      end

      # -- Everything else becomes a path segment ------------------------

      def method_missing(name, *args)
        segment = _to_path_segment(name)
        @buffer << [segment, args]
        self
      end

      private

      def _execute(method, body: nil, query: nil)
        segments = _build_segments
        result = @path_tree.match(segments, method)

        if !result[:valid]
          path = "/" + segments.join("/")
          available = result[:methods]
          if available.empty?
            ::Kernel.raise ::Operaton::InvalidEndpointError.new(
              "INVALID_ENDPOINT",
              "No Operaton API endpoint matches: #{method} #{path}"
            )
          else
            ::Kernel.raise ::Operaton::InvalidEndpointError.new(
              "METHOD_NOT_ALLOWED",
              "#{method} not allowed for #{path}. Valid methods: #{available.map(&:upcase).join(", ")}"
            )
          end
        end

        path = "/" + segments.map { |s| _encode(s) }.join("/")

        case method
        when "GET"
          if query && !query.empty?
            qs = query.map { |k, v| "#{_encode(k.to_s)}=#{_encode(v.to_s)}" }.join("&")
            path = "#{path}?#{qs}"
          end
          @client.get(path)
        when "POST"
          @client.post(path, body || {})
        when "PUT"
          @client.put(path, body || {})
        when "DELETE"
          if query && !query.empty?
            qs = query.map { |k, v| "#{_encode(k.to_s)}=#{_encode(v.to_s)}" }.join("&")
            path = "#{path}?#{qs}"
          end
          @client.delete(path)
        end
      end

      def _build_segments
        segments = []
        @buffer.each do |name, args|
          segments << name
          next if args.nil? || args.empty?
          args.each do |arg|
            segments << arg.to_s
          end
        end
        segments
      end

      # Convert a Ruby method name to an Operaton API path segment.
      # Underscores become hyphens: external_task -> external-task
      # CamelCase passes through: fetchAndLock -> fetchAndLock
      def _to_path_segment(name)
        name.to_s.tr("_", "-")
      end

      def _encode(value)
        ::ERB::Util.url_encode(value.to_s)
      end
    end
  end
end
