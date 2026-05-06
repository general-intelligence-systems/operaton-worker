# frozen_string_literal: true

require "operaton/configuration"
require "operaton/error"
require "operaton/schema"
require "operaton/engine"
require "operaton/bpmn_xml"
require "operaton/test_helpers"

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
