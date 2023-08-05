class AddInitialsToScores < ActiveRecord::Migration[7.0]
  def change
    add_column :scores, :initials, :string, null: true
  end
end
