require 'rails_helper'

RSpec.describe "Scores", type: :request do
  let(:score) { create :published_score }

  context :visitor_actions do
    describe :index do
      it "returns global leaderboard" do
        get scores_url

        expect(response.body).to include "Selfie League Leaderboard"
        expect(response).to have_http_status(:success)
      end
    end

    describe :submit do
      it "creates a score with the given evidence" do
        expect{
          post(current_high_scores_url(
            {
              params: {
                score: attributes_for(
                  :score, :with_base64_evidence_from_velma
                )
              }
            })
          )
        }.to change(Score, :count).by(1)

        expect(response).to have_http_status(302)
      end

      it "sets the title and venue per the associated velma" do
        velma = create :velma,
          title: create(:title), venue: create(:venue)

        expect{
          post(current_high_scores_url(
            {
              params: {
                score: attributes_for(
                  :score, :with_base64_evidence_from_velma,
                  velma_attributes: { mac: velma.mac }
                )
              }
            })
          )
        }.to change(Score, :count).by(1)
        arrived_score = Score.last

        expect(response).to have_http_status(302)
        expect(arrived_score.title).to eq velma.title
        expect(arrived_score.venue).to eq velma.venue
      end
    end
  end

  context :user_actions do
    before(:each) { sign_in create(:user) }

    describe :submitted do
      it "returns recently submitted scores for selection" do
        get submitted_scores_url

        expect(response.body).to include "Recently Arrived Evidence"
        expect(response).to have_http_status(:success)
      end
    end

    describe :selected do
      it "returns selected scores for curation" do
        get selected_scores_url

        expect(response.body).to include "Inspect Selected Evidence"
        expect(response).to have_http_status(:success)
      end
    end

    describe :questionable do
      it "returns selected scores for inspection" do
        get selected_scores_url

        expect(response.body).to include "Curate Scores"
        expect(response).to have_http_status(:success)
      end
    end
  end

  context :admin_actions do
    before(:each) { sign_in create(:user, :admin) }

    describe :destroy do
      it "deletes the given score" do
        delete score_url(score)

        expect(flash.now[:success]).
          to match(/That score has been removed./)

        expect(response).to have_http_status(302)
      end
    end

    describe :arrived do
      it "returns arrived scores for admin eyes only" do
        get arrived_scores_url

        expect(response.body).to include "Arrived Scores"
        expect(response).to have_http_status(:success)
      end
    end

    describe :ignored do
      it "returns ignored scores for admin eyes only" do
        get ignored_scores_url

        expect(response.body).to include "Ignored Scores"
        expect(response).to have_http_status(:success)
      end
    end

    describe :curated do
      it "returns curated scores for admin approval" do
        get curated_scores_url

        expect(response.body).to include "Curated Scores"
        expect(response).to have_http_status(:success)
      end
    end

    describe :published do
      it "returns published scores for admin eyes only" do
        get published_scores_url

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
