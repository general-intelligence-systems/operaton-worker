# frozen_string_literal: true

Operaton::Engine.routes.draw do
  # Discovery endpoint: returns list of registered topic names.
  get "topics", to: "topic#index"

  # Dynamic dispatch: resolves topic_name to the matching *Topic controller.
  post "topics/:topic_name", to: ->(env) {
    topic_name = env["action_dispatch.request.path_parameters"][:topic_name]
    klass = "#{topic_name}_topic".classify.safe_constantize

    unless klass && klass < Operaton::TopicController
      return [404, { "Content-Type" => "application/json" }, ['{"error":"unknown topic"}']]
    end

    klass.action(:create).call(env)
  }
end
