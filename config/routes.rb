Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Authentication routes
  get "signup", to: "registrations#new"
  post "signup", to: "registrations#create"

  get "login", to: "sessions#new"
  post "login", to: "sessions#create"
  delete "logout", to: "sessions#destroy"

  # Email verification
  get "verification/:token", to: "verifications#show", as: :verification
  post "verification/resend", to: "verifications#create", as: :resend_verification

  # Password resets
  get "password_reset", to: "password_resets#new", as: :new_password_reset
  post "password_reset", to: "password_resets#create", as: :password_resets
  get "password_reset/:token/edit", to: "password_resets#edit", as: :edit_password_reset
  patch "password_reset/:token", to: "password_resets#update", as: :password_reset

  # Leagues
  resources :leagues do
    member do
      post :join
      delete :leave
    end
    resources :rounds do
      resources :submissions, only: [:new, :create, :edit, :update, :destroy]
      resources :votes, only: [:new, :create, :edit, :update]
    end
  end

  # League invitations
  get "join/:invite_code", to: "league_invitations#show", as: :league_invitation

  # Defines the root path route ("/")
  root "pages#home"
end
