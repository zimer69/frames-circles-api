# frozen_string_literal: true

Rails.application.routes.draw do
  mount Rswag::Ui::Engine => '/api-docs'
  mount Rswag::Api::Engine => '/api-docs'

  namespace :api do
    namespace :v1 do
      resources :frames, only: %i[create show destroy] do
        resources :circles, only: [:create], controller: 'frame_circles'
      end

      resources :circles, only: %i[index update destroy]
    end
  end
end
