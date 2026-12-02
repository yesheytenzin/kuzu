class Otp < ApplicationRecord
  belongs_to :user

  before_validation :generate_code, :set_expiration, on: :create

  EXPIRATION_TIME = 5.minutes

  def validate_otp(code)
    return 'already verified' if user.is_verified?
    return 'code expired' if Time.current > expires_at
    return 'invalid code' if self.code != code

    user.update!(is_verified: true)
    destroy
    'verified successfully'
  end

  private

  def generate_code
    self.code = SecureRandom.random_number(100000..999999)
  end

  def set_expiration
    self.expires_at = EXPIRATION_TIME.from_now
  end
end
