# frozen_string_literal: true

Rails.application.routes.draw do
  namespace :driver do
    resources :dashboard, only: :index
  end
end
