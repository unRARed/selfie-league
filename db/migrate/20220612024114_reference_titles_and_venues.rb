class ReferenceTitlesAndVenues < ActiveRecord::Migration[7.0]
  def change
    remove_column :scores, :title, :string
    remove_column :scores, :venue, :string
    add_reference :scores, :venue, index: true
    add_reference :scores, :title, index: true
  end
end
