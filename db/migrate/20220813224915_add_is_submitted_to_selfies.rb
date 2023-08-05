class AddIsSubmittedToSelfies < ActiveRecord::Migration[7.0]
  def change
    add_column :selfies, :is_submitted, :boolean,
      default: false, null: false
  end
end
