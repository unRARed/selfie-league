class AddNewFieldsToProfiles < ActiveRecord::Migration[7.0]
  def change
    add_column :profiles, :username, :string,
      index: true, unique: true
    add_column :profiles, :zipcode, :integer,
      index: true
  end
end
