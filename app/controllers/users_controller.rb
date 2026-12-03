class UsersController < ApplicationController
  def create
    @user = User.new(user_params)
    if @user.save
      @user.create_otp!
      mailer = UserMailer.with(user: @user).welcome_email
      mailer.deliver_now!
      render json: { user: @user }, status: :ok
    else
      render json: { errors: @user.errors.full_messages}, status: :unprocessable_entity
    end
  end

  private

  def user_params
    params.expect(user: [:username, :email, :password])
  end
end
