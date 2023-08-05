class AddColorToTitles < ActiveRecord::Migration[7.0]
  def change
    add_column :titles, :color, :string, default: "#CD0A6D", null: false
  end
end
