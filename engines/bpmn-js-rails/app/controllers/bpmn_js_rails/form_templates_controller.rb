module BpmnJsRails
  class FormTemplatesController < ApplicationController
    before_action :set_form_templates, only: %i[index show]
    before_action :set_form_template, only: %i[show edit update destroy create_form]

    def index
      if current_layout == "list"
        @form_template = if params[:form_template_id].present?
          BpmnJsRails::FormTemplate.find_by(id: params[:form_template_id])
        else
          @form_templates.first
        end
      end
    end

    def show; end

    def new
      @form_template = BpmnJsRails::FormTemplate.new
    end

    def create
      @form_template = BpmnJsRails::FormTemplate.new(form_template_params)
      if @form_template.save
        redirect_to @form_template, notice: "Form template was successfully created."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit; end

    def update
      if @form_template.update(form_template_params)
        redirect_to @form_template, notice: "Form template was successfully updated."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @form_template.destroy!
      redirect_to form_templates_path, notice: "Form template was successfully deleted."
    end

    # POST /form_templates/:id/create_form
    def create_form
      form = @form_template.create_form!
      redirect_to edit_form_path(form), notice: "Form created from template."
    end

    private

    def set_form_templates
      @q = BpmnJsRails::FormTemplate.ransack(params[:q])
      @form_templates = @q.result.order(updated_at: :desc)
    end

    def set_form_template
      @form_template = BpmnJsRails::FormTemplate.find(params[:id])
    end

    def form_template_params
      params.require(:form_template).permit(:name, :description).tap do |permitted|
        if params[:form_template][:schema].present?
          permitted[:schema] = JSON.parse(params[:form_template][:schema])
        end
      end
    end
  end
end
