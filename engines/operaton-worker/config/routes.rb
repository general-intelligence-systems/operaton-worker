# frozen_string_literal: true

Operaton::Engine.routes.draw do
  get  "topics",             to: "topic#index"
  post "topics/:topic_name", to: "topic#create"

  scope "rest" do
    get    "/",                  to: "resources#root",   as: :rest_root
    get    ":resource",          to: "resources#index",  as: :resource_index,  constraints: { resource: /[^\/]+/ }
    get    ":resource/new",      to: "resources#new",    as: :resource_new,    constraints: { resource: /[^\/]+/ }
    post   ":resource",          to: "resources#create",                       constraints: { resource: /[^\/]+/ }
    get    ":resource/:id",      to: "resources#show",   as: :resource_show,   constraints: { resource: /[^\/]+/, id: /[^\/]+/ }
    get    ":resource/:id/edit", to: "resources#edit",   as: :resource_edit,   constraints: { resource: /[^\/]+/, id: /[^\/]+/ }
    put    ":resource/:id",      to: "resources#update",                       constraints: { resource: /[^\/]+/, id: /[^\/]+/ }
    patch  ":resource/:id",      to: "resources#update",                       constraints: { resource: /[^\/]+/, id: /[^\/]+/ }
  end
end
