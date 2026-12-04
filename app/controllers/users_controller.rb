class UsersController < ApplicationController
  def create
    @user = User.new(user_params)
    if @user.save
      Otp.update_otp_fields(@user.id)
      otp_row = Otp.find_by(user_id: @user.id)
      
      UserMailer.welcome_email(@user).deliver_now

      render json: { user: @user, code: otp_row.code }, status: :ok
    else
      render json: { errors: @user.errors.full_messages}, status: :unprocessable_entity
    end
  end

  private

  def user_params
    params.expect(user: [:username, :email, :password])
  end
end
