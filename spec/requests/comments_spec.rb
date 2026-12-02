require 'rails_helper'

RSpec.describe "Comments", type: :request do
  let!(:user) { User.create(username: 'Yeshey Tenzin', email: 'test@mail.com', password: 'test123', is_verified: true) }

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

  describe "POST /posts/:post_id/comments" do
    it "creates a new comment" do
      post create_comment_path(user_post.id), headers: header, params: { comment: { body: "NewComment" } }
      expect(response).to have_http_status(:created)
      expect(response.body).to include("NewComment")
      expect(user_post.comments.count).to eq(2)
    end
  end

  describe "PUT /posts/:post_id/comments/:comment_id" do
    it "updates a comment" do
      expect(comment.body).to eq("Test body")
      put update_comment_path(user_post.id, comment.id), headers: header, params: { comment: { body: "Updated Comment" } }
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Updated Comment")
    end
  end

  describe "delete /posts/:post_id/comments/:comment_id" do
    it "deletes a comment" do
      expect(user_post.comments.count).to eq(1)
      delete delete_comment_path(user_post.id, comment.id), headers: header
      expect(response).to have_http_status(:no_content)
      expect(user_post.comments.count).to eq(0)
    end

    it "returns an error if the comment does not exist" do
      delete delete_comment_path(user_post.id, 999), headers: header
      expect(response).to have_http_status(:not_found)
    end

    it "deletes a particular comment" do
      comment1 = Comment.create(body: 'Test body 1', post_id: user_post.id, user_id: user.id)
      expect(user_post.comments.count).to eq(2)
      delete delete_comment_path(user_post.id, comment1.id), headers: header
      expect(user_post.comments.count).to eq(1)
      delete delete_comment_path(user_post.id, comment.id), headers: header
      expect(user_post.comments.count).to eq(0)
    end
  end
end
