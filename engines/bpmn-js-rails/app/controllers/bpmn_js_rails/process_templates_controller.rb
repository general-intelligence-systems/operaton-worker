module BpmnJsRails
  class ProcessTemplatesController < ApplicationController
    before_action :set_process_templates, only: %i[index show]
    before_action :set_process_template, only: %i[show edit update destroy create_process]

    def index
      if current_layout == "list"
        @process_template = if params[:process_template_id].present?
          BpmnJsRails::ProcessTemplate.find_by(id: params[:process_template_id])
        else
          @process_templates.first
        end
      end
    end

    def show; end

    def new
      @process_template = BpmnJsRails::ProcessTemplate.new
    end

    def create
      @process_template = BpmnJsRails::ProcessTemplate.new(process_template_params)
      if @process_template.save
        redirect_to @process_template, notice: "Process template was successfully created."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit; end

    def update
      if @process_template.update(process_template_params)
        redirect_to @process_template, notice: "Process template was successfully updated."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @process_template.destroy!
      redirect_to process_templates_path, notice: "Process template was successfully deleted."
    end

    # POST /process_templates/:id/create_process
    def create_process
      process = @process_template.create_process!
      redirect_to edit_process_path(process), notice: "Process created from template."
    end

    private

    def set_process_templates
      @q = BpmnJsRails::ProcessTemplate.ransack(params[:q])
      @process_templates = @q.result.order(updated_at: :desc)
    end

    def set_process_template
      @process_template = BpmnJsRails::ProcessTemplate.find(params[:id])
    end

    def process_template_params
      params.require(:process_template).permit(:name, :description, :xml)
    end
  end
end
