class OtpController < ApplicationController
  def validate
    user = User.find_by(id: params[:user_id])
    otp_row = Otp.find_by(user_id: user.id)

    if otp_row.nil?
      render json: { error: 'no otp found' }, status: :unprocessable_entity
      return
    end

    result = Otp.validate_otp(code = params[:code], user = user)
    render json: { message: result }
  end
end
