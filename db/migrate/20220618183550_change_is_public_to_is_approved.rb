class ChangeIsPublicToIsApproved < ActiveRecord::Migration[7.0]
  def change
    rename_column :scores, :is_public, :is_approved
  end
end
