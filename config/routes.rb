Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html
  root to: "scores#index"

  if Rails.env.development?
    get 'typography', to: "landing_pages#typography"
  end

  devise_for :users, controllers: {
    sessions: 'users/sessions'
  }

  get "at/:venue_slug", to: "scores#venue_index"

  scope "/scores", as: :scores do
    get "submitted", to: "scores#submitted"
    get "selected", to: "scores#selected"
    get "curated", to: "scores#curated"
    get "published", to: "scores#published"
  end
  get "evidence", to: redirect("/scores/submitted")

  resources :scores, only: [:index, :edit, :show, :update, :destroy] do
    member do
      get :preview
      patch :select
      patch :ignore
    end
  end
  post "current-high-scores", to: "scores#submit"

  # mount RailsAdmin::Engine => '/shadow-knows', as: 'rails_admin'
  resources :selfies do
    collection do
      get :mine, as: 'my'
    end
  end

  resources :venues, path: 'at', only: [:show]

  namespace :landing_pages, path: '/' do
    get "how-it-works", to: "how_it_works"
    get "suggest"
  end

  # Per https://edgeguides.rubyonrails.org/\
  #   active_storage_overview.html#putting-a-cdn-in-front-of-active-storage
  direct :cdn_image do |model, options|
    expires_in = options.delete(:expires_in) { ActiveStorage.urls_expire_in }

    if model.respond_to?(:signed_id)
      route_for(
        :rails_service_blob_proxy,
        model.signed_id(expires_in: expires_in),
        model.filename,
        options.merge(host: Rails.application.config.asset_host)
      )
    else
      signed_blob_id = model.blob.signed_id(expires_in: expires_in)
      variation_key  = model.variation.key
      filename       = model.blob.filename

      route_for(
        :rails_blob_representation_proxy,
        signed_blob_id,
        variation_key,
        filename,
        options.merge(host: Rails.application.config.asset_host)
      )
    end
  end
end
