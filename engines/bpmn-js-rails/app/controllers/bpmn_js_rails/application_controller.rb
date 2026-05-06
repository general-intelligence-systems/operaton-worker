# frozen_string_literal: true

module BpmnJsRails
  class ApplicationController < ::ApplicationController
    before_action :configure_layout

    private

    def configure_layout
      session[:bpmn_layout] = params[:layout_view] if params[:layout_view].present?
    end

    def current_layout
      session[:bpmn_layout] || "table"
    end
    helper_method :current_layout
  end
end
