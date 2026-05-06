module BpmnJsRails
  class FormsController < ApplicationController
    before_action :set_forms, only: %i[index show]
    before_action :set_form, only: %i[show edit update destroy playground_for_form publish save_as_template]

    def index
      if current_layout == "list"
        @form = if params[:form_id].present?
          BpmnJsRails::Form.find_by(id: params[:form_id])
        else
          @forms.first
        end
      end
    end

    def show; end

    def new
      @form = BpmnJsRails::Form.new
    end

    def create
      @form = BpmnJsRails::Form.new(form_params)
      if @form.save
        redirect_to @form, notice: "Form was successfully created."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit; end

    # GET /forms/playground (standalone scratch pad)
    def playground
      @form = BpmnJsRails::Form.new
    end

    # GET /forms/:id/playground (playground for existing form)
    def playground_for_form
      render :playground
    end

    def update
      if @form.update(form_params)
        redirect_to @form, notice: "Form was successfully updated."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    # POST /forms/:id/publish
    def publish
      @form.publish!
      redirect_to @form, notice: "Form published as v#{@form.current_version_number}."
    end

    def destroy
      @form.soft_delete!
      redirect_to forms_path, notice: "Form was successfully deleted."
    end

    # POST /forms/:id/save_as_template
    def save_as_template
      template = BpmnJsRails::FormTemplate.create!(
        name: @form.name,
        description: @form.description,
        schema: @form.schema
      )
      redirect_to template, notice: "Form saved as template."
    end

    private

    def set_forms
      @q = BpmnJsRails::Form.alive.ransack(params[:q])
      @forms = @q.result.order(updated_at: :desc)
    end

    def set_form
      @form = BpmnJsRails::Form.find(params[:id])
    end

    def form_params
      params.require(:form).permit(:name, :description, :status).tap do |permitted|
        if params[:form][:schema].present?
          permitted[:schema] = JSON.parse(params[:form][:schema])
        end
      end
    end
  end
end
