module BpmnJsRails
  class ProcessesController < ApplicationController
    before_action :set_processes, only: %i[index show]
    before_action :set_process, only: %i[show edit update destroy save_as_template deploy start]

    def index
      if current_layout == "list"
        @process = if params[:process_id].present?
          BpmnJsRails::Process.find_by(id: params[:process_id])
        else
          @processes.first
        end
      end
    end

    def show; end

    def new
      @process = BpmnJsRails::Process.new
    end

    def create
      @process = BpmnJsRails::Process.new(process_params)
      if @process.save
        redirect_to @process, notice: "Process was successfully created."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit; end

    def update
      if @process.update(process_params)
        redirect_to @process, notice: "Process was successfully updated."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @process.destroy!
      redirect_to processes_path, notice: "Process was successfully deleted."
    end

    # POST /processes/:id/deploy
    def deploy
      client = Operaton::Client.new
      client.deploy_process(@process.name, @process.xml, filename: "#{@process.name.parameterize}.bpmn")
      @process.publish!
      redirect_to @process, notice: "Deployed to Operaton successfully."
    rescue Operaton::ApiError => e
      redirect_to @process, alert: "Deploy failed: #{e.message}"
    end

    # POST /processes/:id/start
    def start
      bpmn = Operaton::BpmnXml.new(@process.xml)
      client = Operaton::Client.new
      result = client.start_process(bpmn.process_id)
      redirect_to @process, notice: "Process instance started (ID: #{result['id']})"
    rescue Operaton::ApiError => e
      redirect_to @process, alert: "Start failed: #{e.message}"
    end

    # POST /processes/:id/save_as_template
    def save_as_template
      template = BpmnJsRails::ProcessTemplate.create!(
        name: @process.name,
        description: @process.description,
        xml: @process.xml
      )
      redirect_to template, notice: "Process saved as template."
    end

    private

    def set_processes
      @q = BpmnJsRails::Process.ransack(params[:q])
      @processes = @q.result.order(updated_at: :desc)
    end

    def set_process
      @process = BpmnJsRails::Process.find(params[:id])
    end

    def process_params
      key = params.key?(:process) ? :process : :diagram
      params.require(key).permit(:name, :description, :status, :xml)
    end
  end
end
