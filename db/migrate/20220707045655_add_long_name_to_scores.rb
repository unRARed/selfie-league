class AddLongNameToScores < ActiveRecord::Migration[7.0]
  def change
    add_column :scores, :long_name, :string
    add_column :titles, :is_long_name, :boolean,
      null: false, default: false
  end
end
