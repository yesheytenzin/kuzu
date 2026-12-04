require 'rails_helper'

RSpec.describe "Sign-in", type: :request do
  include ActiveSupport::Testing::TimeHelpers
  let(:user_one) do
    { user: { username: 'user_one', email: 'test@mail.com', password: 'password123' } }
  end
  let(:user_two) do
    { user: { username: 'user_two', email: 'test1@mail.com', password: 'password123' } }
  end

  describe "POST /signup" do
    it "creates a user" do
      expect(User.count).to eq(0)

      post signup_path, params: user_one
      post signup_path, params: user_two

      expect(User.count).to eq(2)
    end

    # TODO: check for invalid fields

    it 'verify users from otp' do
      post signup_path, params: user_one
      user = User.find_by(email: user_one[:user][:email])
      otp_row = Otp.find_by(user_id: user.id)

      expect(user.is_verified).to eq(false)
      code = otp_row.code
      otp_params = { user_id: user.id, code: code }

      post validate_otp_path, params: otp_params

      user.reload
      expect(user.is_verified).to eq(true)
    end

    it 'expired codes to be rejected' do
      post signup_path, params: user_one
      user = User.find_by(email: user_one[:user][:email])
      otp_row = Otp.find_by(user_id: user.id)

      expect(user.is_verified).to eq(false)
      code = otp_row.code
      otp_params = { user_id: user.id, code: code }

      travel 6.minutes do
        post validate_otp_path, params: otp_params
      end

      user.reload
      expect(user.is_verified).to eq(false)
      expect(response.body).to include("code expired")
    end

    it 'user enters invalid code' do
      post signup_path, params: user_one
      user = User.find_by(email: user_one[:user][:email])

      expect(user.is_verified).to eq(false)
      otp_params = { user_id: user.id, code: '000001' }

      post validate_otp_path, params: otp_params

      user.reload
      expect(user.is_verified).to eq(false)
      expect(response.body).to include("invalid code")
    end
  end
end
