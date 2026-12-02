class OtpController < ApplicationController
  def validate
    user = User.find_by(id: params[:user_id])

    if user.otp.nil?
      render json: { error: 'no otp found' }, status: :unprocessable_entity
      return
    end

    result = user.otp.validate_otp(params[:code])
    render json: { message: result }
  end
end
