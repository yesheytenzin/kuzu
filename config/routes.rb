Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  # Login routes
  post "login", to: "sessions#create"
  delete "logout", to: "sessions#destroy"

  #Signup
  post "signup", to: "users#create", as: :signup

  # Post routes
  get "posts", to: "posts#index"
  get "posts/:id", to: "posts#show", as: :post
  post "posts", to: "posts#create", as: :create_post
  put "posts/:id", to: "posts#update", as: :update_post
  delete "posts/:id", to: "posts#destroy", as: :delete_post

  # Comment routes
  get "posts/:post_id/comments", to: "comments#index", as: :all_comment
  get "posts/:post_id/comments/:comment_id", to: "comments#show", as: :show_comment
  post "posts/:post_id/comments", to: "comments#create", as: :create_comment
  put "posts/:post_id/comments/:comment_id", to: "comments#update", as: :update_comment
  delete "posts/:post_id/comments/:comment_id", to: "comments#destroy", as: :delete_comment

  # Vote routes
  get "posts/:post_id/comments/:id/votes", to: "votes#score", as: :comment_vote_score
  get "posts/:id/votes", to: "votes#score", as: :post_vote_score
  post "posts/:id/votes", to: "votes#vote", as: :post_vote
  post "posts/:post_id/comments/:id/vote", to: "votes#vote", as: :comment_vote

  # Membership routes
  post "communities/:community_id/memberships", to: "memberships#create"
  post "communities/:community_id/memberships/:membership_id", to: "memberships#destroy"

  # Otp routes
  post "otp/validate", to: "otp#validate", as: :validate_otp
  post "otp/send", to: "otp#send", as: :send_otp
end
