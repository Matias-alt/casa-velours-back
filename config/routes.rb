Rails.application.routes.draw do
  namespace :api do
    namespace :v1 do
      resources :products, only: :index
      resources :orders, only: :show
      resources :bank_transfer_orders, only: :create
      resources :webpay_transactions, only: :create do
        collection do
          get :commit
          post :commit
        end
      end
      namespace :admin do
        resources :orders, only: [ :index, :update ]
      end
    end
  end

  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Defines the root path route ("/")
  # root "posts#index"
end
