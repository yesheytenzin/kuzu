class Otp < ApplicationRecord

  EXPIRATION_TIME = 5.minutes

  def self.validate_otp(code, user)
    return "already verified" if user.is_verified?

    otp_row = Otp.find_by(user_id: user.id)

    return "no code found" if otp_row.nil?
    return "code expired" if Time.current > otp_row.expires_at
    return "invalid code" if otp_row.code != code

    user.update!(is_verified: true)
    otp_row.destroy
    "verified successfully"
  end

  def self.update_otp_fields(user_id)
    set_user_id(user_id)
    Otp.where(user_id: user_id).update_all(code: generate_code, expires_at: set_expiration)
  end

  private

  def self.set_user_id(id)
    Otp.create!(user_id: id)
  end

  def self.generate_code(otp = nil)
    loop do
      code = SecureRandom.random_number(100000..999999)
      return code unless Otp.exists?(code: code)
    end
  end

  def self.set_expiration
    EXPIRATION_TIME.from_now
  end
end
