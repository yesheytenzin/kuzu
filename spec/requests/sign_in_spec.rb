require 'rails_helper'

RSpec.describe "Sign-in", type: :request do
  let(:user_one) do
    { user: { username: 'user_one', email: 'test@mail.com', password: 'password123' } }
  end
  let(:user_two) do
    { user: { username: 'user_two', email: 'test1@mail.com', password: 'password123' } }
  end

  describe "POST /signup" do
    it "create a user" do
      expect(User.count).to eq(0)

      post signup_path, params: user_one
      post signup_path, params: user_two

      expect(User.count).to eq(2)
    end

    # TODO: check for all validations (invalid, uniqueness)
  end
end
