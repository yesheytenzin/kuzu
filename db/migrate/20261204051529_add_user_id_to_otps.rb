class AddUserIdToOtps < ActiveRecord::Migration[8.1]
  def change
    add_column :otps, :user_id, :string
    add_index :otps, :user_id
  end
end