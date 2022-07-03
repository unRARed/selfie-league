require 'rails_helper'

RSpec.describe ElevateScoresJob, type: :job do
  let(:title) { create :title }
  let(:venue) { create :venue }

  describe :perform do
    it "sets arrived scores elevated when similar to published scores" do
      prior_published1 = create :published_score,
        title: title, venue: venue
      prior_published1.evidence.attach(
        io: File.open(Rails.root.
          join('spec', 'support', 'published-1.jpg')
        ),
        filename: "published-1.jpg"
      )
      prior_published2 = create :published_score,
        title: title, venue: venue
      prior_published2.evidence.attach(
        io: File.open(Rails.root.
          join('spec', 'support', 'published-2.jpg')
        ),
        filename: "published-2.jpg"
      )
      elevation_candidate = create :arrived_score,
        title: title, venue: venue
      elevation_candidate.evidence.attach(
        io: File.open(Rails.root.
          join('spec', 'support', 'published-3.jpg')
        ),
        filename: "published-3.jpg"
      )
      skip_candidate = create :arrived_score,
        title: title, venue: venue
      skip_candidate.evidence.attach(
        io: File.open(Rails.root.
          join('spec', 'support', 'not-published.jpg')
        ),
        filename: "not-published.jpg"
      )
      expect(elevation_candidate.is_elevated).to eq(false)
      expect(elevation_candidate.is_elevated).to eq(false)

      ElevateScoresJob.perform_now

      expect(elevation_candidate.reload.is_elevated).to eq(true)
      expect(skip_candidate.reload.is_elevated).to eq(false)
    end

    it "bypasses arrived scores nearly identical to published scores"
  end
end
