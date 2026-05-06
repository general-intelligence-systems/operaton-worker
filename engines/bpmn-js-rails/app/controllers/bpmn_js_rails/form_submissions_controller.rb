module BpmnJsRails
  class FormSubmissionsController < ApplicationController
    before_action :set_form
    before_action :set_form_submission, only: %i[show edit update destroy submit]

    # GET /forms/:form_id/form_submissions
    def index
      @form_submissions = @form.form_submissions.order(created_at: :desc)
    end

    # GET /forms/:form_id/form_submissions/:id
    def show; end

    # GET /forms/:form_id/form_submissions/new
    def new
      @form_version = @form.current_version

      if @form_version.nil?
        redirect_to @form, alert: "This form has no published version. Publish it first."
        return
      end

      @form_submission = @form_version.form_submissions.new
    end

    # POST /forms/:form_id/form_submissions
    def create
      @form_version = @form.current_version

      if @form_version.nil?
        redirect_to @form, alert: "This form has no published version. Publish it first."
        return
      end

      @form_submission = @form_version.form_submissions.new(form_submission_params)

      if @form_submission.save
        redirect_to form_form_submission_path(@form, @form_submission),
                    notice: "Submission was successfully created."
      else
        render :new, status: :unprocessable_entity
      end
    end

    # GET /forms/:form_id/form_submissions/:id/edit
    def edit
      @form_version = @form_submission.form_version

      unless @form_submission.draft?
        redirect_to form_form_submission_path(@form, @form_submission),
                    alert: "Submitted submissions cannot be edited."
        return
      end
    end

    # PATCH/PUT /forms/:form_id/form_submissions/:id
    def update
      unless @form_submission.draft?
        redirect_to form_form_submission_path(@form, @form_submission),
                    alert: "Submitted submissions cannot be edited."
        return
      end

      if @form_submission.update(form_submission_params)
        redirect_to form_form_submission_path(@form, @form_submission),
                    notice: "Submission was successfully updated."
      else
        @form_version = @form_submission.form_version
        render :edit, status: :unprocessable_entity
      end
    end

    # POST /forms/:form_id/form_submissions/:id/submit
    def submit
      @form_submission.submit!
      redirect_to form_form_submission_path(@form, @form_submission),
                  notice: "Submission was finalized."
    end

    # DELETE /forms/:form_id/form_submissions/:id
    def destroy
      unless @form_submission.draft?
        redirect_to form_form_submissions_path(@form),
                    alert: "Submitted submissions cannot be deleted."
        return
      end

      @form_submission.destroy!
      redirect_to form_form_submissions_path(@form),
                  notice: "Submission was successfully deleted."
    end

    private

    def set_form
      @form = BpmnJsRails::Form.find(params[:form_id])
    end

    def set_form_submission
      @form_submission = @form.form_submissions.find(params[:id])
    end

    def form_submission_params
      params.require(:form_submission).permit(:status).tap do |permitted|
        if params[:form_submission][:data].present?
          permitted[:data] = JSON.parse(params[:form_submission][:data])
        end
      end
    end
  end
end
