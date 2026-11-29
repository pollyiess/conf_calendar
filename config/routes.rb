Rails.application.routes.draw do
  root "conferences#index" # Сделаем список конференций главной страницей сайта

  devise_for :users

  resources :conferences do
    resource :bookmark, only: %i[create destroy]
  end
  resource :profile, only: :show

  get "up" => "rails/health#show", as: :rails_health_check
end
