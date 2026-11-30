require 'rails_helper'

RSpec.describe "Comments", type: :request do
  let!(:user) { User.create(username: 'Yeshey Tenzin', email: 'test@mail.com', password: 'test123') }

  let!(:user_post) { Post.create(title: 'Test title', body: 'Test body', user_id: user.id) }

  let!(:comment) { Comment.create(body: 'Test body', post_id: user_post.id, user_id: user.id) }

  let(:header) do
    post "/login", params: { user: { email: user.email, password: 'test123' } }
    { "Authorization" => "Bearer #{JSON.parse(response.body)['token']}" }
  end

  describe "GET /posts/:post_id/comments" do

    it "returns all comments" do
      get all_comment_path(user_post.id), headers: header
      expect(response).to be_successful
      expect(response.body).to include("Test body")
      expect(user_post.comments.count).to eq(1)
    end
  end
end
