# frozen_string_literal: true

module Operaton
  module ResourcesHelper
    def resource_title(resource_name)
      resource_name.tr("-", " ").titleize
    end

    def resource_columns(items)
      return [] if items.empty?
      # Use keys from first item, prioritize common ones
      keys = items.first.keys
      priority = %w[id key name type status state topicName workerId]
      sorted = priority.select { |k| keys.include?(k) } + (keys - priority)
      sorted.first(6)
    end
  end
end
