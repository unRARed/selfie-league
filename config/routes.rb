Rails.application.routes.draw do
  # Define your application routes per the DSL in
  # https://guides.rubyonrails.org/routing.html

  root to: "landing_pages#index"

  get "stamp", to: "landing_pages#stamp"

  if Rails.env.development?
    get 'typography', to: "landing_pages#typography"
  end

  scope :turbo do
    # for iOS app to read config from Rails server
    get 'ios', to: "turbo#ios"
  end
  devise_for :users, controllers: {
    sessions: 'users/sessions'
  }

  get 'profile', to: "profiles#edit"
  patch 'profile', to: "profiles#update"
  resources :scores, only: [:index, :edit, :show, :update] do
    collection do
      post :index

      get :submitted
      post :submitted

      get :selected
      post :selected

      get :claimable
      post :claimable

      get :questionable
      post :questionable
    end

    member do
      get :preview
      get :status
      get :question
      get :claim
      patch :select
      post :create_from_selfie
    end
  end

  namespace :admin do
    resources :scores, only: [:destroy] do
      collection do
        get :arrived
        post :arrived
        get :curated
        post :curated
        get :published
        post :published
        get :ignored
        post :ignored
        get :claims, as: 'claim'
        post :claims
      end

      member do
        get :verify_claims
        patch :resolve_claim
        patch :ignore
      end
    end
  end

  get "evidence", to: redirect("/scores/submitted")
  post "current-high-scores", to: "scores#submit"

  resources :score_engagements, only: [:create, :destroy]

  # mount RailsAdmin::Engine => '/shadow-knows', as: 'rails_admin'
  resources :selfies do
    collection do
      get :mine, as: 'my'
      post :mine
    end
  end

  # only admins can destroy venues
  resources :venues, except: [:destroy] do
    collection do
      get :titles
    end
  end

  namespace :landing_pages, path: '/' do
    get "how-it-works", to: "how_it_works"
    get "suggest"
    get "leaderboard"
    get "signed-in", to: "signed_in"

    # dev-only
    get "ui"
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

  get "*any", via: :all, to: "landing_pages#not_found",
    constraints: lambda { |request|
      !request.path.include?("rails/active_storage")
    }
end
