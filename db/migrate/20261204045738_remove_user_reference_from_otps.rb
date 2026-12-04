class RemoveUserReferenceFromOtps < ActiveRecord::Migration[8.1]
  def change
    remove_reference :otps, :user, foreign_key: true
  end
end
