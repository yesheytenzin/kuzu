
class User < ApplicationRecord
  has_secure_password
  has_many :posts, dependent: :destroy
  has_one :otp, dependent: :destroy

  validates :username, presence: true
  validates :email, presence: true, uniqueness: true
end
