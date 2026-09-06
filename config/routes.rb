Rails.application.routes.draw do
  devise_for :users

  root "home#index"
  get "acerca", to: "home#acerca"

  resources :events do
    resources :resources, only: [ :new, :create ]
  end

  resources :routes do
    resources :resources, only: [ :new, :create ]
  end

  resources :ar_sessions, only: [ :index, :show ] do
    member do
      get :gps
    end
    collection do
      get :markers_print
    end
  end

  resources :recorridos, only: [ :index, :show ] do
    member do
      post :complete
    end
  end

  post "cine/evaluate", to: "cine#evaluate"
  post "cine/repaso", to: "cine#repaso"
  post "cine/rate", to: "cine#rate"

  resources :concept_maps do
    resources :resources, only: [ :new, :create ]
  end

  resources :resources

  resource :gamification, only: [ :show ], controller: :gamification

  get "timeline", to: "timeline#index"
  get "search", to: "search#index"

  namespace :admin do
    resources :users
  end

  get "up" => "rails/health#show", as: :rails_health_check

  mount ActionCable.server => "/cable"
end
