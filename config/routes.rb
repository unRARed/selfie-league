Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html
  root to: "scores#index"

  devise_for :users, controllers: {
    sessions: 'users/sessions'
  }

  resources :scores, only: [:index, :edit, :show, :update]
  get "at/:venue_slug", to: "scores#venue_index"

  # for the Spy Cam - TODO: change path and then update devices
  resources :scores, path: "current-high-scores", only: [:create]
  get "evidence", to: "scores#evidence"

  # mount RailsAdmin::Engine => '/shadow-knows', as: 'rails_admin'
end
