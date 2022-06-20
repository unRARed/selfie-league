class AddIsSelectedToScores < ActiveRecord::Migration[7.0]
  def change
    add_column :scores, :is_selected, :boolean,
      null: false, default: false
  end
end
