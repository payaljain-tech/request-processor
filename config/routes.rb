Rails.application.routes.draw do
  namespace :api do
    resources :requests, only: [:create, :show] do
      member do
        post :cancel
      end
    end
  end
end
