require 'rails_helper'

RSpec.describe PurgeStaleScoresJob, type: :job do
  describe :perform do
    it "deletes ignored (submitted) scores more than 1 day old" do
      recent_score =
        create :score, created_at: 23.hours.ago
      ignored_score =
        create :score, created_at: 24.hours.ago
      expect{PurgeStaleScoresJob.perform_now}.
        to change(Score, :count).by(-1)
      expect {ignored_score.reload}.
        to raise_error ActiveRecord::RecordNotFound
      expect {recent_score.reload}.
        not_to raise_error ActiveRecord::RecordNotFound
    end

    it "deletes stale (selected, uncurated) scores more than 1 week old" do
      recent_score = create :score, :selected,
        created_at: 6.days.ago
      stale_score = create :score, :selected,
        created_at: 8.days.ago
      expect{PurgeStaleScoresJob.perform_now}.
        to change(Score, :count).by(-1)
      expect {stale_score.reload}.
        to raise_error ActiveRecord::RecordNotFound
      expect {recent_score.reload}.
        not_to raise_error ActiveRecord::RecordNotFound
    end
  end
end
