Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  root "home#show"

  resource :session, only: %i[ new create destroy ]
  resources :users, only: %i[ new create ]
  resources :invitations, only: %i[ create destroy ]

  # Temporary: shows a Vue page rendered by Rails. Replaced by the match page.
  resource :vue_example, only: :show, path: "vue-example"

  # Temporary: compares live props with a handwritten channel.
  resource :real_time_example, only: %i[ show create ], path: "real-time-example"
end
