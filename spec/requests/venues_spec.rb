require 'rails_helper'

RSpec.describe "Venues", type: :request do
  let(:venue) { create :venue }
  let(:score) { create :published_score, venue: venue }

  describe :show do
    it "returns index of scores set at venue per given :venue_slug" do
      # NOTE: need to use _url or will result in 301
      #       (seems to be due to devise auth boilerplate)
      get venue_url(venue.slug)

      expect(response.body).to include venue.name
      expect(response).to have_http_status(:success)
    end
  end
end
