# frozen_string_literal: true

class DashboardController < ApplicationController
  def index
    @engine_url = Operaton.configuration.engine_url
  end
end
