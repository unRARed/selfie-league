require 'rails_helper'

RSpec.describe Score, type: :model do
  context :instance_methods do
    describe :evidence_thumb do
      it "returns a variant at given :size" do
        score = create :score

        expect(
          score.evidence_thumb(200).variation.transformations[:crop]
        ).to eq "200x200+0+0"
        expect(
          score.evidence_thumb(200).variation.transformations[:quality]
        ).to eq 80
      end
    end

    describe :initials do
      context "with associated profile" do
        it "returns the initials saved on the profile record" do
          score = create :score, :claimed

          expect(score.initials).to eq score.profile.initials
        end
      end

      it "returns the initials saved to the record" do
        score = create :score, :curated

        expect(score.initials).to eq score.initials
      end
    end
  end

  context :hooks do
    context :before_validation do
      describe :sanitize_initials do
        it "converts initials to upcase, max 3 chars"
      end
    end
  end
end
