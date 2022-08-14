class AddSelfieReferenceToScores < ActiveRecord::Migration[7.0]
  def change
    add_reference :scores, :selfie, index: true
  end
end
