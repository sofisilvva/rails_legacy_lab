require 'sidekiq/web'

Rails.application.routes.draw do
  mount Sidekiq::Web => '/sidekiq'

  resources :accounts, only: [:index, :show] do
    resources :transactions, only: [:create]
  end

  root 'accounts#index'
end
