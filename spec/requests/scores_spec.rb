require 'rails_helper'

RSpec.describe "Scores", type: :request do
  let(:score) { create :published_score }

  context :visitor_actions do
    describe :index do
      it "returns the highest score for each title" do
        get scores_url

        expect(response.body).to include "Highest Scores"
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

        expect(response.body).to include "New Evidence"
        expect(response).to have_http_status(:success)
      end
    end

    describe :selected do
      it "returns selected scores for curation" do
        create :selected_score

        get selected_scores_url

        expect(response.body).to include "Process Evidence"
        expect(response).to have_http_status(:success)
      end
    end

    describe :questionable do
      it "returns curated scores for vouching/disputing" do
        create :curated_score

        get questionable_scores_url

        expect(response.body).to include "Curate Scores"
        expect(response).to have_http_status(:success)
      end
    end
  end
end
