require 'rails_helper'

class TestAuthClass
  include Authenticable
end

RSpec.describe "Sessions", type: :request do
  let!(:user) { User.create(username: 'Karma Tashi', email: 'test@mail.com', password: 'test123', is_verified: true) }
  describe "POST /login" do
    it 'returns a token with valid params' do
      post "/login", params: { user: { email: user.email, password: 'test123' } }
      expect(response.status).to eq(200)
      expect(JSON.parse(response.body).has_key?("token")).to eq(true)
    end

    it 'returns a valid JWT token with valid params' do
      post "/login", params: { user: { email: user.email, password: 'test123' } }
      token = JSON.parse(response.body)["token"]
      expect(TestAuthClass.new.signature_check?(token)).to eq(true)
    end

    it 'returns a token with user id payload' do
      post "/login", params: { user: { email: user.email, password: 'test123' } }
      token = JSON.parse(response.body)["token"]
      decoded_token = TestAuthClass.new.decode(token)
      expect(decoded_token.first.key?("user_id")).to eq(true)
    end

    it 'returns error message with invalid params' do
      post "/login", params: { user: { email: user.email, password: 'test1234' } }
      expect(response.status).to eq(401)
      expect(JSON.parse(response.body)["login"]).to eq("failed")
    end
  end
end
