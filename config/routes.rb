Rails.application.routes.draw do
  # Devise pages (login, sign up, password...) are still normal Rails HTML pages
  devise_for :users

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # ===== JSON API used by React =====
  # namespace :api + namespace :v1 gives URLs like /api/v1/checklists
  # and controllers in app/controllers/api/v1/
  # defaults: { format: :json } means every answer is JSON (rendered by jbuilder views)
  namespace :api, defaults: { format: :json } do
    namespace :v1 do
      resources :procedures, only: [:show, :create] do
        resources :messages, only: [:create]
      end

      resources :checklists, only: [:index, :show, :destroy] do
        resources :steps, only: [] do
          member { patch :toggle }
        end
        resources :documents, only: [] do
          member { patch :toggle }
        end
      end
    end
  end

  # ===== The React app =====
  # The home page AND every other HTML URL (/checklists, /procedures/3...) load the same page:
  # pages#app sends an empty <div id="root">, then React (React Router) decides what to display.
  root to: "pages#app"
  get "*path", to: "pages#app", constraints: ->(request) { request.format.html? }
end
