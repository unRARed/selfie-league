class AddIsElevatedToScores < ActiveRecord::Migration[7.0]
  def change
    add_column :scores, :is_elevated, :boolean,
      null: false, default: false
  end
end
