class OtpController < ApplicationController
  def validate
    user = set_user

    unless user
      render json: { error: 'no user found' }, status: :unprocessable_entity
      return
    end

    otp_row = Otp.find_by(user_id: user.id)

    if otp_row.nil?
      render json: { error: 'no otp found' }, status: :unprocessable_entity
      return
    end

    result = Otp.validate_otp(params[:code], user)
    render json: { message: result }
  end

  def resend
    user = set_user

    unless user
      render json: { error: 'no user found' }, status: :unprocessable_entity
      return
    end

    otp_row = Otp.find_by(user_id: user.id)

    if otp_row && Time.current < otp_row.created_at + 1.minute
      render json: { error: 'too many request' }, status: :unprocessable_entity
      return
    end

    otp_row.destroy if otp_row
    Otp.update_otp_fields(user.id)
    UserMailer.welcome_email(@user).deliver_now

    render json: { message: 'success'}
  end

  private

  def set_user
    @user = User.find_by(id: params[:user_id])
  end
end
