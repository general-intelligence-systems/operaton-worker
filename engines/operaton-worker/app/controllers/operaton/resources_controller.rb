# frozen_string_literal: true

module Operaton
  # Single controller that handles all Operaton REST resources dynamically.
  #
  # The resource name is determined by the :resource URL parameter.
  # Uses the Operaton::Client to proxy requests to the engine.
  #
  class ResourcesController < ActionController::Base
    layout "application"

    RESOURCES = %w[
      authorization
      batch
      decision-definition
      decision-requirements-definition
      deployment
      engine
      event-subscription
      execution
      external-task
      filter
      group
      incident
      job
      job-definition
      metrics
      process-definition
      process-instance
      task
      tenant
      user
      variable-instance
      version
    ].freeze

    before_action :set_resource_name, except: [:root]
    before_action :set_item, only: [:show, :edit, :update]

    # GET /operaton
    def root
    end

    # GET /operaton/:resource
    def index
      @items = client.get("/#{@resource_name}")
      @items = Array(@items) unless @items.is_a?(Array)
    rescue Operaton::ApiError => e
      @error = e.message
      @items = []
    end

    # GET /operaton/:resource/:id
    def show
    end

    # GET /operaton/:resource/new
    def new
      @data = {}
      @fields = SchemaFields.call(@resource_name, @data)
    end

    # POST /operaton/:resource
    def create
      body = clean_params(params[:resource]&.to_unsafe_h || {})
      @item = client.post("/#{@resource_name}/create", body)
      redirect_to operaton.resource_index_path(resource: @resource_name)
    rescue Operaton::ApiError => e
      @error = e.message
      @data = body || {}
      @fields = SchemaFields.call(@resource_name, @data)
      render :new, status: :unprocessable_entity
    end

    # GET /operaton/:resource/:id/edit
    def edit
      @data = @item
      @fields = SchemaFields.call(@resource_name, @data)
    end

    # PUT/PATCH /operaton/:resource/:id
    def update
      body = clean_params(params[:resource]&.to_unsafe_h || {})
      client.put("/#{@resource_name}/#{params[:id]}", body)
      redirect_to operaton.resource_show_path(resource: @resource_name, id: params[:id])
    rescue Operaton::ApiError => e
      @error = e.message
      @data = body || @item
      @fields = SchemaFields.call(@resource_name, @data)
      render :edit, status: :unprocessable_entity
    end

    private

      def set_resource_name
        @resource_name = params[:resource]
        unless RESOURCES.include?(@resource_name)
          head :not_found
        end
      end

      def set_item
        @item = client.get("/#{@resource_name}/#{params[:id]}")
      rescue Operaton::ApiError => e
        @error = e.message
        @item = {}
      end

      def client
        @client ||= Operaton::Client.new
      end

      def clean_params(obj)
        case obj
        when Hash
          obj.each_with_object({}) do |(k, v), result|
            cleaned = clean_params(v)
            result[k] = cleaned unless cleaned == "" || (cleaned.is_a?(Hash) && cleaned.empty?)
          end
        when Array
          obj.map { |v| clean_params(v) }.reject { |v| v == "" }
        else
          obj
        end
      end
  end
end
