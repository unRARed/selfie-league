Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html
  get "/", to: redirect("/current-high-scores")

  root to: "scores#index"

  devise_for :users, controllers: {
    sessions: 'users/sessions'
  }
  # Defines the root path route ("/")
  # root "articles#index"
  resources :scores, path: "current-high-scores", only: [:create, :index]
  get "evidence", to: "scores#evidence"

  # mount RailsAdmin::Engine => '/shadow-knows', as: 'rails_admin'
end
