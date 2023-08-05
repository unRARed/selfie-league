require 'rails_helper'

RSpec.describe "Admin::Scores", type: :request do
  let(:score) { create :published_score }

  context :admin_actions do
    before(:each) { sign_in create(:user, :admin) }

    describe :destroy do
      it "deletes the given score" do
        delete admin_score_url(score)

        expect(flash.now[:success]).
          to match(/That score has been removed./)

        expect(response).to have_http_status(302)
      end
    end

    describe :arrived do
      it "returns arrived scores for admin eyes only" do
        get arrived_admin_scores_url

        expect(response.body).to include "Arrived Scores"
        expect(response).to have_http_status(:success)
      end
    end

    describe :ignored do
      it "returns ignored scores for admin eyes only" do
        get ignored_admin_scores_url

        expect(response.body).to include "Ignored Scores"
        expect(response).to have_http_status(:success)
      end
    end

    describe :curated do
      it "returns curated scores for admin approval" do
        create :curated_score

        get curated_admin_scores_url

        expect(response.body).to include "Publish Scores"
        expect(response).to have_http_status(:success)
      end
    end

    describe :published do
      it "returns published scores for admin eyes only" do
        create :published_score

        get published_admin_scores_url

        expect(response.body).to include "Published Scores"
        expect(response).to have_http_status(:success)
      end
    end

    describe :update do
      it "updates the given score" do
        patch score_url(score, params: {score: {value: 12345 }})

        expect(flash.now[:success]).
          to match(/That score has been updated/)

        expect(response).to have_http_status(302)
      end
    end
  end
end
