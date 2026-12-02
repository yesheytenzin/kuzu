class CreateOtps < ActiveRecord::Migration[8.1]
  def change
    create_table :otps, id: :uuid do |t|
      t.references :user, null: false, foreign_key: true, type: :uuid
      t.string :code
      t.datetime :expires_at

      t.timestamps
    end
  end
end
