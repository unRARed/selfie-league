class CreateScores < ActiveRecord::Migration[7.0]
  def change
    create_table :scores do |t|
      t.integer :value
      t.string :title
      t.string :venue
      t.boolean :is_public
      t.references :profile, index: true, null: true

      t.timestamps
    end
  end
end
