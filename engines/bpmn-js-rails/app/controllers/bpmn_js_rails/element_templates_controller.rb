# frozen_string_literal: true

module BpmnJsRails
  class ElementTemplatesController < ApplicationController
    before_action :set_element_templates, only: %i[index show]
    before_action :set_element_template, only: %i[show edit update destroy]

    def index
      if current_layout == "list"
        @element_template = if params[:element_template_id].present?
          BpmnJsRails::ElementTemplate.find_by(id: params[:element_template_id])
        else
          @element_templates.first
        end
      end
    end

    def show; end

    def new
      @element_template = BpmnJsRails::ElementTemplate.new
    end

    def create
      @element_template = BpmnJsRails::ElementTemplate.new(element_template_params)
      if @element_template.save
        redirect_to @element_template, notice: "Element template was successfully created."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit; end

    def update
      if @element_template.update(element_template_params)
        redirect_to @element_template, notice: "Element template was successfully updated."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @element_template.destroy!
      redirect_to element_templates_path, notice: "Element template was successfully deleted."
    end

    private

    def set_element_templates
      @q = BpmnJsRails::ElementTemplate.ransack(params[:q])
      @element_templates = @q.result.order(updated_at: :desc)
    end

    def set_element_template
      @element_template = BpmnJsRails::ElementTemplate.find(params[:id])
    end

    def element_template_params
      params.require(:element_template).permit(:name, :template_id, :description).tap do |permitted|
        if params[:element_template][:schema].present?
          permitted[:schema] = JSON.parse(params[:element_template][:schema])
        end
      end
    end
  end
end
