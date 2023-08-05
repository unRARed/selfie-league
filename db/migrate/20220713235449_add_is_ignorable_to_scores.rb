class AddIsIgnorableToScores < ActiveRecord::Migration[7.0]
  def change
    add_column :scores, :is_ignorable, :boolean,
      null: false, default: false
  end
end
