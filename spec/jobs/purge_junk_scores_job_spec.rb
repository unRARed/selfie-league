require 'rails_helper'

RSpec.describe PurgeJunkScoresJob, type: :job do
  describe :perform do
    it "deletes stale (submitted more than 8 hours ago) score" do
      recent_score =
        create :score, created_at: 7.hours.ago
      stale_score =
        create :score, created_at: 8.hours.ago
      expect{PurgeJunkScoresJob.perform_now}.
        to change(Score, :count).by(-1)
      expect {stale_score.reload}.
        to raise_error ActiveRecord::RecordNotFound
      expect {recent_score.reload}.
        not_to raise_error ActiveRecord::RecordNotFound
    end

    it "deletes abandoned (selected 3 days ago but uncurated) scores" do
      recent_score = create :score, :selected,
        created_at: 2.days.ago
      abandoned_score = create :score, :selected,
        created_at: 4.days.ago
      expect{PurgeJunkScoresJob.perform_now}.
        to change(Score, :count).by(-1)
      expect {abandoned_score.reload}.
        to raise_error ActiveRecord::RecordNotFound
      expect {recent_score.reload}.
        not_to raise_error ActiveRecord::RecordNotFound
    end
  end
end
