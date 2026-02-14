Rails.application.routes.draw do
  devise_for :users
  get "videos/index"
  get "videos/show"
  get "channels/index"
  get "channels/new"
  get "channels/create"
  get "channels/destroy"
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  root "videos#index"
  resources :channels, only: [:index, :new, :create, :destroy, :edit, :update]
  resources :videos, only: [:index, :show] do
    member do
      patch :summarize
    end
  end
  resources :rss_feeds, only: [:index, :create, :destroy] do
    resources :subscriptions, only: [:create, :destroy]
    member do
      post :fetch_articles
    end
    collection do
      post :fetch_articles # 전체 갱신용
    end
  end

  resources :rss_articles, only: [:index, :show] do
    resources :comments, only: [:create, :destroy]
    member do
      patch :summarize
      patch :toggle_saved
    end
  end
  resources :topic_trackers, only: [:index, :create, :destroy]
  resources :recommendations, only: [:index] do
    post :update_interests, on: :collection
  end
  get 'search', to: 'search#index'
  get 'newsletter/preview', to: 'newsletters#preview', as: :newsletter_preview
  resource :sync, only: [:create]
end
