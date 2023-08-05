class AddNewFieldsToVenues < ActiveRecord::Migration[7.0]
  def change
    add_column :venues, :metadata, :jsonb
    add_column :venues, :postal_code, :string
    add_column :venues, :street_address, :string
    add_column :venues, :city, :string
    add_column :venues, :state, :string
    add_column :venues, :phone, :string
    add_column :venues, :website, :string
    add_column :venues, :hours_of_operation, :string
    add_column :venues, :is_active, :boolean,
      default: false, null: false
    add_reference :venues, :submitter,
      index: true, foreign_key: { to_table: :users }

    # Venue.all.each{|v| v.update! is_active: true, postal_code: "00000" }
  end
end
