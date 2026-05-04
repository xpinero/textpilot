Rails.application.routes.draw do
  devise_for :users

  root "conversations#index"

  get "up" => "rails/health#show", as: :rails_health_check

  namespace :webhooks do
    post "twilio/inbound_sms", to: "twilio#inbound_sms"
  end

  resources :conversations, only: [ :index, :show ] do
    member do
      patch :resolve
    end
    resources :messages, only: [ :create ] do
      member do
        patch :approve
        patch :edit_and_send
      end
    end
  end

  resources :contacts, only: [ :index, :show, :edit, :update ]
  resources :response_templates

  get "ai_settings", to: "ai_settings#index", as: :ai_settings
  patch "ai_settings", to: "ai_settings#update"

  mount MissionControl::Jobs::Engine, at: "/jobs"
end
