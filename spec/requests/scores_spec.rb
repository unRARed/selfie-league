require 'rails_helper'

RSpec.describe "Scores", type: :request do
  let(:score) { create :published_score, venue: venue }

  describe :index do
    it "returns global leaderboard" do
      get scores_url

      expect(response.body).to include "Selfie League Leaderboard"
      expect(response).to have_http_status(:success)
    end
  end

  describe :submitted do
    it "returns recently submitted scores for selection" do
      sign_in create(:user)
      get submitted_scores_url

      expect(response.body).to include "New Evidence"
      expect(response).to have_http_status(:success)
    end
  end

  describe :selected do
    it "returns selected scores for curation" do
      sign_in create(:user)
      get selected_scores_url

      expect(response.body).to include "Evidence for Curation"
      expect(response).to have_http_status(:success)
    end
  end

  describe :selected do
    it "returns selected scores for curation" do
      sign_in create(:user)
      get selected_scores_url

      expect(response.body).to include "Evidence for Curation"
      expect(response).to have_http_status(:success)
    end
  end

  describe :arrived do
    it "returns arrived scores for admin eyes only" do
      sign_in create(:user, :admin)
      get arrived_scores_url

      expect(response.body).to include "Arrived Scores"
      expect(response).to have_http_status(:success)
    end
  end

  describe :ignored do
    it "returns ignored scores for admin eyes only" do
      sign_in create(:user, :admin)
      get ignored_scores_url

      expect(response.body).to include "Ignored Scores"
      expect(response).to have_http_status(:success)
    end
  end

  describe :curated do
    it "returns curated scores for admin approval" do
      sign_in create(:user, :admin)
      get curated_scores_url

      expect(response.body).to include "Curated Scores"
      expect(response).to have_http_status(:success)
    end
  end

  describe :published do
    it "returns published scores for admin eyes only" do
      sign_in create(:user, :admin)
      get published_scores_url

      expect(response.body).to include "Published Scores"
      expect(response).to have_http_status(:success)
    end
  end
end
