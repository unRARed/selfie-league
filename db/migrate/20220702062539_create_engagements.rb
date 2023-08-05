class CreateEngagements < ActiveRecord::Migration[6.1]
  def change
    create_table :engagements do |t|
      t.references :engageable, polymorphic: true,
        index: true, null: false
      t.references :user, null: false, foreign_key: true, index: true
      t.string :kind, null: false, default: "vouch"

      t.timestamps
    end
  end
end
