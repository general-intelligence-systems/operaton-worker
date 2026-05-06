module BpmnJsRails
  class DecisionsController < ApplicationController
    before_action :set_decisions, only: %i[index show]
    before_action :set_decision, only: %i[show edit update destroy save_as_template]

    def index
      if current_layout == "list"
        @decision = if params[:decision_id].present?
          BpmnJsRails::Decision.find_by(id: params[:decision_id])
        else
          @decisions.first
        end
      end
    end

    def show; end

    def new
      @decision = BpmnJsRails::Decision.new
    end

    def create
      @decision = BpmnJsRails::Decision.new(decision_params)
      if @decision.save
        redirect_to @decision, notice: "Decision was successfully created."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit; end

    def update
      if @decision.update(decision_params)
        redirect_to @decision, notice: "Decision was successfully updated."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @decision.destroy!
      redirect_to decisions_path, notice: "Decision was successfully deleted."
    end

    # POST /decisions/:id/save_as_template
    def save_as_template
      template = BpmnJsRails::DecisionTemplate.create!(
        name: @decision.name,
        description: @decision.description,
        xml: @decision.xml
      )
      redirect_to template, notice: "Decision saved as template."
    end

    private

    def set_decisions
      @q = BpmnJsRails::Decision.ransack(params[:q])
      @decisions = @q.result.order(updated_at: :desc)
    end

    def set_decision
      @decision = BpmnJsRails::Decision.find(params[:id])
    end

    def decision_params
      params.require(:decision).permit(:name, :description, :status, :xml)
    end
  end
end
