require 'rails_helper'

RSpec.describe "ScoreEngagements", type: :request do
  let(:score) { create :curated_score }

  before(:each) { sign_in create(:user) }

  describe :create do
    it "vouches" do
      expect{
        post score_engagements_url({
            params: {
              engagement: { engageable_id: score.id, kind: 'vouch' }
            }
          }
        )
      }.to change(Engagement, :count).by(1)

      expect(Engagement.last.kind).to eq "vouch"
      expect(response).to have_http_status(302)
    end

    it "claims" do
      expect{
        post score_engagements_url({
            params: {
              engagement: { engageable_id: score.id, kind: 'claim' }
            }
          }
        )
      }.to change(Engagement, :count).by(1)

      expect(Engagement.last.kind).to eq "claim"
      expect(response).to have_http_status(302)
    end

    it "disputes" do
      expect{
        post score_engagements_url({
            params: {
              engagement: { engageable_id: score.id, kind: 'dispute' }
            }
          }
        )
      }.to change(Engagement, :count).by(1)

      expect(Engagement.last.kind).to eq "dispute"
      expect(response).to have_http_status(302)
    end
  end

  describe :destroy do
    it "deletes the given record" do
      engagement = create :score_claim,
        engageable: score,
        user: User.last

      expect{
        delete score_engagement_url(engagement, {
            params: {
              engagement: { engageable_id: score.id, kind: 'claim' }
            }
          }
        )
      }.to change(Engagement, :count).by(-1)
      expect(response).to have_http_status(302)
    end
  end
end
