require 'rails_helper'

class TestAuth
  include Authenticable
end
# login only, keep payload whatever it return
RSpec.describe "Votes", type: :request do
  let!(:user) { User.create(username: 'Karma Tashi', email: 'test@mail.com', password: 'test123', is_verified: true) }
  let!(:another_user) { User.create(username: 'Tashi Karma', email: 'test_one@mail.com', password: 'test123', is_verified: true) }
  let(:user_post) { Post.create(title: 'Test title', body: 'Test body', user_id: user.id) } # named as user_post instead of post because conflicts with the post method
  let(:comment) { Comment.create(body: 'Test body', post_id: user_post.id, user_id: user.id) }
  let(:header) do
    post "/login", params: { user: { email: user.email, password: 'test123' } }
    { "Authorization" => "Bearer #{JSON.parse(response.body)['token']}" }
  end
  let(:another_header) do
    post "/login", params: { user: { email: another_user.email, password: 'test123' } }
    { "Authorization" => "Bearer #{JSON.parse(response.body)['token']}" }
  end

  describe 'Get votes for a comment/post' do
    it 'return votes for a post' do
      expect(user_post.votes.count).to eq(0)
      post post_vote_path(user_post.id), headers: header, params: { votable_type: 'Post', vote_type: 'upvote' }
      get post_path(user_post.id), headers: header

      expect(user_post.votes.count).to eq(1)
      expect(response).to have_http_status(:ok)
      expect(user_post.votes.last.vote_type).to eq('upvote')
    end

    it 'return votes for a comment' do
      expect(comment.votes.count).to eq(0)
      post comment_vote_path(user_post.id, comment.id), headers: header, params: { votable_type: 'Comment', vote_type: 'upvote' }
      get show_comment_path(user_post.id, comment.id), headers: header

      expect(comment.votes.count).to eq(1)
      expect(response).to have_http_status(:ok)
      expect(comment.votes.last.vote_type).to eq('upvote')
    end
  end

  describe 'Get score for comment/post' do
    it 'return score for a post' do
      get post_vote_score_path(user_post.id), headers: header
      expect(JSON.parse(response.body)).to eq({ "vote_score" => 0 })

      post post_vote_path(user_post.id), headers: header, params: { votable_type: 'Post', vote_type: 'upvote' }
      post post_vote_path(user_post.id), headers: another_header, params: { votable_type: 'Post', vote_type: 'upvote' }
      get post_vote_score_path(user_post.id), headers: header

      expect(JSON.parse(response.body)).to eq({ "vote_score" => 2 })
    end

    it 'return negative score for a post' do
      get post_vote_score_path(user_post.id), headers: header
      expect(JSON.parse(response.body)).to eq({ "vote_score" => 0 })

      post post_vote_path(user_post.id), headers: header, params: { votable_type: 'Post', vote_type: 'downvote' }
      post post_vote_path(user_post.id), headers: another_header, params: { votable_type: 'Post', vote_type: 'downvote' }
      get post_vote_score_path(user_post.id), headers: header

      expect(JSON.parse(response.body)).to eq({ "vote_score" => -2 })
    end

    it 'return score for a comment' do
      get comment_vote_score_path(user_post.id, comment.id), headers: header
      expect(JSON.parse(response.body)).to eq({ "vote_score" => 0 })

      post comment_vote_path(user_post.id, comment.id), headers: header, params: { votable_type: 'Comment', vote_type: 'upvote' }
      post comment_vote_path(user_post.id, comment.id), headers: another_header, params: { votable_type: 'Comment', vote_type: 'upvote' }
      get comment_vote_score_path(user_post.id, comment.id), headers: header

      expect(JSON.parse(response.body)).to eq({ "vote_score" => 2 })
    end

    it 'return negative score for a post' do
      get comment_vote_score_path(user_post.id, comment.id), headers: header
      expect(JSON.parse(response.body)).to eq({ "vote_score" => 0 })

      post comment_vote_path(user_post.id, comment.id), headers: header, params: { votable_type: 'Comment', vote_type: 'downvote' }
      post comment_vote_path(user_post.id, comment.id), headers: another_header, params: { votable_type: 'Comment', vote_type: 'downvote' }
      get comment_vote_score_path(user_post.id, comment.id), headers: header

      expect(JSON.parse(response.body)).to eq({ "vote_score" => -2 })
    end
  end

  describe 'unvote or toggle vote' do
    it 'passing same vote for a post/comment' do
      post comment_vote_path(user_post.id, comment.id), headers: header, params: { votable_type: 'Comment', vote_type: 'downvote' }
      get comment_vote_score_path(user_post.id, comment.id), headers: header
      expect(JSON.parse(response.body)).to eq({ "vote_score" => -1 })

      post comment_vote_path(user_post.id, comment.id), headers: header, params: { votable_type: 'Comment', vote_type: 'downvote' }
      get comment_vote_score_path(user_post.id, comment.id), headers: header
      expect(JSON.parse(response.body)).to eq({ "vote_score" => 0 })
    end

    it 'toggle vote for post/comment' do
      post comment_vote_path(user_post.id, comment.id), headers: header, params: { votable_type: 'Comment', vote_type: 'downvote' }
      get comment_vote_score_path(user_post.id, comment.id), headers: header
      expect(JSON.parse(response.body)).to eq({ "vote_score" => -1 })

      post comment_vote_path(user_post.id, comment.id), headers: header, params: { votable_type: 'Comment', vote_type: 'upvote' }
      get comment_vote_score_path(user_post.id, comment.id), headers: header
      expect(JSON.parse(response.body)).to eq({ "vote_score" => 1 })
    end
  end
end
