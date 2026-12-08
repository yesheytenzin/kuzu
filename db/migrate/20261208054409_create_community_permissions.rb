class CreateCommunityPermissions < ActiveRecord::Migration[8.1]
  def change
    create_table :community_permissions, id: :uuid do |t|
      t.references :role, null: false, foreign_key: true, type: :uuid
      t.references :permission, null: false, foreign_key: true, type: :uuid
      t.references :community, null: false, foreign_key: true, type: :uuid
      t.boolean :permission_enabled, null: false, default: false
      t.timestamps
    end
  end
end
