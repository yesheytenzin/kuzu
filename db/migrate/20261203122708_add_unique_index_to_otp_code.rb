class AddUniqueIndexToOtpCode < ActiveRecord::Migration[8.1]
  def change
    add_index :otps, :code, unique: true
  end
end
