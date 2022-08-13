class AddIsClaimAttemptedToScores < ActiveRecord::Migration[7.0]
  def change
    add_column :scores, :is_claim_attempted, :boolean,
      default: false, null: false
  end
end
