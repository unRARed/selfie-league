class AddIsProcessedToScores < ActiveRecord::Migration[7.0]
  def change
    add_column :scores, :is_processed, :boolean,
      null: false, default: false
  end
end
