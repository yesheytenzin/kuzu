require 'rails_helper'

RSpec.describe "Posts", type: :request do
  let!(:user) { create(:user) }
  let!(:another_user) { create(:user, username: 'test_user2', email: 'test@gmail.com') }
  let!(:user_post) { create(:post, user_id: user.id) } # named as user_post instead of post because conflict with the post method
  let!(:another_post) { create(:post, title: 'Second Post', user_id: another_user.id) }
  let!(:header) do
    post "/login", params: { user: { email: user.email, password: user.password } }
    { "Authorization" => "Bearer #{JSON.parse(response.body)['token']}" }
  end
  let!(:another_header) do
    post "/login", params: { user: { email: another_user.email, password: another_user.password } }
    { "Authorization" => "Bearer #{JSON.parse(response.body)['token']}" }
  end

  describe "GET /show" do
    it 'return post count' do

      get post_path(user_post.id), headers: header
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)

      expect(json["id"]).to eq(user_post.id)
      expect(json["title"]).to eq(user_post.title)
      expect(json["body"]).to eq(user_post.body)
      expect(json["user_id"]).to eq(user.id)
    end
  end

  describe "GET /index" do
    it 'return all post' do
      get posts_path, headers: header

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json.size).to eq(2)
    end
  end

  describe "POST /create" do
    it 'create a post' do
      post create_post_path, headers: another_header, params: { post: {  title: 'title 1', body: 'body 1' } }

      expect(response).to have_http_status(:created)
      json = JSON.parse(response.body)
      expect(json["user_id"]).to eq(another_post.user_id)
    end
  end

  describe "PATCH /update" do
    it 'update a post' do
      put update_post_path(user_post.id), headers: header, params: { post: {title: 'title 1', body: 'body 1' } }
      expect(response).to have_http_status(:ok)

      json = JSON.parse(response.body)
      expect(json["title"]).to eq('title 1')
      expect(json["body"]).to eq('body 1')
    end
  end

  describe "DELETE /delete" do
    it 'delete a post' do
      delete delete_post_path(user_post.id), headers: header
      expect(response).to have_http_status(:ok)

      expect(response.body).to eq("post deleted")
    end
  end
end
