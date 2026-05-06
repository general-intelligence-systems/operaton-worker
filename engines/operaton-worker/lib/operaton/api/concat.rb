# frozen_string_literal: true

require "string_builder"

module Operaton
  module Api
    # StringBuilder concat handler that renders a method chain into URL path segments.
    #
    # Convention:
    #   - Bare methods become path segments (underscores → hyphens):
    #       .external_task -> ["external-task"]
    #   - Methods with args inject the arg as a path segment after the method name:
    #       .external_task("task-123") -> ["external-task", "task-123"]
    #   - CamelCase segments pass through unchanged:
    #       .fetchAndLock -> ["fetchAndLock"]
    #
    class Concat
      def self.call(buffer)
        new(buffer).segments
      end

      def initialize(buffer)
        @buffer = buffer.respond_to?(:to_a) ? buffer.to_a : buffer
      end

      def segments
        result = []

        @buffer.each do |entry|
          case entry
          when Symbol
            next
          when Array
            name, args = entry
            next unless name.is_a?(String)

            # Convert underscores to hyphens for kebab-case API paths
            segment = name.tr("_", "-")
            result << segment

            next if args.nil? || args.empty?
            args.each do |arg|
              next if arg.is_a?(Hash)
              result << arg.to_s
            end
          end
        end

        result
      end
    end
  end
end
