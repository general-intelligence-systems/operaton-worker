# frozen_string_literal: true

require "operaton/configuration"
require "operaton/engine"

module Operaton
  class << self
    def configuration
      @configuration ||= Configuration.new
    end

    def configure
      yield(configuration)
    end
  end
end
