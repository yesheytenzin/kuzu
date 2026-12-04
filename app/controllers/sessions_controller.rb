class SessionsController < ApplicationController

  include Authenticable
  def create
    @user = User.find_by(email: login_params[:email])

    if @user.nil?
      return render json: { error: "user not found" }
    end

    if !@user.is_verified
      return render json: { error: "user not verified" }
    end

    if @user.authenticate(login_params[:password])
      payload = { sub: @user.id, iat: Time.now.to_i, exp: 10.minutes.from_now.to_i }
      render json: { token: encode(payload), login: "successful" }, status: :ok
    else
      render json: { login: "failed" }, status: :unauthorized
    end
  end

  def destroy
    render json: { logout: "successful" }, status: :ok
  end

  private

  def login_params
    params.expect(user: [ :email, :password ])
  end
end
