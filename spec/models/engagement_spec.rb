require "rails_helper"

RSpec.describe Engagement, :type => :model do
  subject { build :engagement }

  it { is_expected.to have_db_column(:engageable_id).of_type(:integer) }
  it { is_expected.to have_db_column(:engageable_type).of_type(:string) }

  it { is_expected.to belong_to(:engageable) }

  context "validation" do
    let(:score) { create :score }
    let(:user) { create :user }
    let(:other_user) { create :user }

    it "allows the same engagement for different users" do
      score.engagements.create! kind: "vouch", user: user

      expect(score.vouch_for(user)).to eq Engagement.last
      score.engagements.create!(kind: "vouch", user: other_user)
      expect(Engagement.count).to eq 2
    end

    it "does not allow the same engagement for the same user" do
      score.engagements.create! kind: "vouch", user: user

      expect(score.vouch_for(user)).to eq Engagement.last
      expect{score.engagements.create!(kind: "vouch", user: user)}.
        to raise_error(
          ActiveRecord::RecordInvalid, /Kind has already been taken/
        )
      expect(Engagement.count).to eq 1
    end
  end
end
