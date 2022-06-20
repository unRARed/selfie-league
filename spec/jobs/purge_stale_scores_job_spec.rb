require 'rails_helper'

RSpec.describe PurgeStaleScoresJob, type: :job do
  describe :perform do
    it "deletes untouched scores, submitted more than 24 hours ago" do
      recent_score =
        create :score, created_at: 23.hours.ago
      stale_score =
        create :score, created_at: 24.hours.ago
      expect{PurgeStaleScoresJob.perform_now}.
        to change(Score, :count).by(-1)
      expect(recent_score)
      expect {stale_score.reload}.
        to raise_error ActiveRecord::RecordNotFound
      expect {recent_score.reload}.
        not_to raise_error ActiveRecord::RecordNotFound
    end
  end
end
