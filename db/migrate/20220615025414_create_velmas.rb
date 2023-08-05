class CreateVelmas < ActiveRecord::Migration[7.0]
  def change
    create_table :velmas do |t|
      t.string :mac, index: true
      t.references :user, foreign_key: true, index: true
      t.references :title, foreign_key: true, index: true
      t.references :venue, foreign_key: true, index: true

      t.timestamps
    end

    add_reference :scores, :velma, foreign_key: true, null: true
  end
end
