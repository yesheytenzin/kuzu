class UserMailer < ApplicationMailer
  default from: 'user@kuzu.email' # this domain must be verified with Resend
  def welcome_email
    @user = params[:user]
    mail(to: [@user.email], subject: 'OTP CODE')
  end
end