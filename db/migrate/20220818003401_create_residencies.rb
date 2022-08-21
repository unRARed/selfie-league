class CreateResidencies < ActiveRecord::Migration[7.0]
  def change
    create_table :residencies do |t|
      t.references :title, null: false, foreign_key: true
      t.references :venue, null: false, foreign_key: true
      t.boolean :is_current, null: false, default: true

      t.timestamps
    end
  end
end
