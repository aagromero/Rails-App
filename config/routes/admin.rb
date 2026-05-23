# frozen_string_literal: true

Rails.application.routes.draw do
  namespace :admin do
    mount GoodJob::Engine => "good_job"

    resources :dashboard, only: :index
    resources :users
    resources :tenants
  end
end
