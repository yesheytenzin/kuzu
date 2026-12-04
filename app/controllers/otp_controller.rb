class OtpController < ApplicationController
  def validate
    user = set_user
    otp_row = Otp.find_by(user_id: user.id)

    if otp_row.nil?
      render json: { error: 'no otp found' }, status: :unprocessable_entity
      return
    end

    result = Otp.validate_otp(code = params[:code], user = user)
    render json: { message: result }
  end

  def resend
    user = set_user

    return 'no user found' unless user

    otp_row = Otp.find_by(user_id: user.id)

    if otp_row
      otp_row.destroy
    end

    Otp.update_otp_fields(user.id)
    new_otp = Otp.find_by(user_id: user.id)

    render json: { code: new_otp.code }
  end

  private

  def set_user
    @user = User.find_by(id: params[:user_id])
  end
end
