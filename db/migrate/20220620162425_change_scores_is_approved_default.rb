class ChangeScoresIsApprovedDefault < ActiveRecord::Migration[7.0]
  def change
    change_column_default :scores, :is_approved, false
  end
end
