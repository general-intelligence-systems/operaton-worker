module BpmnJsRails
  class DecisionTemplatesController < ApplicationController
    before_action :set_decision_templates, only: %i[index show]
    before_action :set_decision_template, only: %i[show edit update destroy create_decision]

    def index
      if current_layout == "list"
        @decision_template = if params[:decision_template_id].present?
          BpmnJsRails::DecisionTemplate.find_by(id: params[:decision_template_id])
        else
          @decision_templates.first
        end
      end
    end

    def show; end

    def new
      @decision_template = BpmnJsRails::DecisionTemplate.new
    end

    def create
      @decision_template = BpmnJsRails::DecisionTemplate.new(decision_template_params)
      if @decision_template.save
        redirect_to @decision_template, notice: "Decision template was successfully created."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit; end

    def update
      if @decision_template.update(decision_template_params)
        redirect_to @decision_template, notice: "Decision template was successfully updated."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @decision_template.destroy!
      redirect_to decision_templates_path, notice: "Decision template was successfully deleted."
    end

    # POST /decision_templates/:id/create_decision
    def create_decision
      decision = @decision_template.create_decision!
      redirect_to edit_decision_path(decision), notice: "Decision created from template."
    end

    private

    def set_decision_templates
      @q = BpmnJsRails::DecisionTemplate.ransack(params[:q])
      @decision_templates = @q.result.order(updated_at: :desc)
    end

    def set_decision_template
      @decision_template = BpmnJsRails::DecisionTemplate.find(params[:id])
    end

    def decision_template_params
      params.require(:decision_template).permit(:name, :description, :xml)
    end
  end
end
