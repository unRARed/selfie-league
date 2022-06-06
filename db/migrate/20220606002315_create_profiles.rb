class CreateProfiles < ActiveRecord::Migration[7.0]
  def change
    create_table :profiles do |t|
      t.string :initials
      t.string :first_name
      t.string :last_name
      t.references :user, index: true, null: true

      t.timestamps
    end
  end
end
