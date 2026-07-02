# config/routes.rb
Rails.application.routes.draw do
  mount Rswag::Ui::Engine => '/api-docs'
  mount Rswag::Api::Engine => '/api-docs'
  # 1. Твой рабочий API для тестов и curl
  namespace :api do
    namespace :v1 do
      resources :tasks, only: [:index, :create, :update, :destroy]
      resources :task_instances, only: [:create]
    end
  end

  # 2. НОВЫЕ МАРШРУТЫ ДЛЯ ИНТЕРФЕЙСА (Добавляем их строго ниже блока api)
  resources :tasks, only: [:new, :create, :index]
  
  # Делаем главную страницу (localhost:3000) списком задач
  root "tasks#index"
end