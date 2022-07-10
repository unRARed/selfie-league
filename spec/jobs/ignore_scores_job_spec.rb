require 'rails_helper'

RSpec.describe IgnoreScoresJob, type: :job do
  let(:title) { create :title }
  let(:venue) { create :venue }

  describe :perform do
    it "sets arrived scores ignored when matching prior-ignored score" do
      velma_identified_score = create :score,
        title: title, venue: venue
      velma_identified_score.evidence.attach(
        io: File.open(Rails.root.
          join('spec', 'support', 'not-junk.jpg')
        ),
        filename: "not-junk.jpg"
      )
      prior_ignored_score = create :arrived_score, :ignored,
        title: title, venue: venue
      prior_ignored_score.evidence.attach(
        io: File.open(Rails.root.
          join('spec', 'support', 'junk-1.jpg')
        ),
        filename: "junk-1.jpg"
      )
      similar_score = create :arrived_score,
        title: title, venue: venue
      similar_score.evidence.attach(
        io: File.open(Rails.root.
          join('spec', 'support', 'junk-2.jpg')
        ),
        filename: "junk-2.jpg"
      )
      expect(prior_ignored_score.is_ignored).to eq(true)
      expect(similar_score.is_ignored).to eq(false)

      IgnoreScoresJob.perform_now(records: Score.arrived)

      expect(similar_score.reload.is_ignored).to eq(true)
    end

    it "can incorrectly set arrived score ignored" do
      prior_ignored_score = create :arrived_score, :ignored,
        title: title, venue: venue
      prior_ignored_score.evidence.attach(
        io: File.open(Rails.root.
          join('spec', 'support', 'not-published.jpg')
        ),
        filename: "not-published.jpg"
      )
      false_positive = create :arrived_score,
        title: title, venue: venue
      false_positive.evidence.attach(
        io: File.open(Rails.root.
          join('spec', 'support', 'published-1.jpg')
        ),
        filename: "published-1.jpg"
      )
      expect(prior_ignored_score.is_ignored).to eq(true)
      expect(false_positive.is_ignored).to eq(false)

      IgnoreScoresJob.perform_now(records: Score.arrived)

      expect(false_positive.reload.is_ignored).to eq(true)
    end
  end
end
