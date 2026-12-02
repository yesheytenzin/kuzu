require 'rails_helper'
include Authenticable

RSpec.describe 'JWT encode/decode' do
  let(:secret) { 'test-secret' }
  let(:user) { User.create!(username: "KarmaT", email: "karma@mail.com", password_digest: "pass123", is_verified: true) }
  let(:payload) { { user_id: user.id } }

  it 'encodes and decodes a token' do
    token = encode(payload)
    decoded_payload = decode(token)
    expect(decoded_payload.first["user_id"]).to eq(user.id)
  end
end
