BpmnJsRails::Engine.routes.draw do
  resources :element_templates

  # Template routes defined first so /processes/templates matches before /processes/:id
  scope :processes do
    resources :templates, controller: "process_templates", as: "process_templates" do
      member do
        post :create_process
      end
    end
  end

  scope :decisions do
    resources :templates, controller: "decision_templates", as: "decision_templates" do
      member do
        post :create_decision
      end
    end
  end

  scope :forms do
    resources :templates, controller: "form_templates", as: "form_templates" do
      member do
        post :create_form
      end
    end
  end

  resources :processes do
    member do
      post :deploy
      post :start
      post :save_as_template
    end
  end

  resources :forms do
    collection do
      get :playground
    end
    member do
      get :playground, action: :playground_for_form
      post :publish
      post :save_as_template
    end
    resources :form_submissions, only: [:index, :show, :new, :create, :edit, :update, :destroy] do
      member do
        post :submit
      end
    end
  end

  resources :decisions do
    member do
      post :save_as_template
    end
  end
end
