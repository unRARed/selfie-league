class ChangeIsApprovedNotNullOnScores < ActiveRecord::Migration[7.0]
  def change
    change_column_null :scores, :is_approved, false,
      default: false
  end
end
