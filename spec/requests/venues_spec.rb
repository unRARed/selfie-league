require 'rails_helper'

RSpec.describe "Venues", type: :request do
  let(:venue) { create :venue }
  let(:score) { create :published_score, venue: venue }

  context :user_actions do
    let!(:user) { create :user }

    before(:each) { sign_in user }

    describe :create do
      it "lets a user suggest a new venue for consideration" do
        expect{post(venues_url(format: :turbo_stream,
          params: { venue: attributes_for(:venue) }
        ))}.to change(Venue, :count).by(1)

        venue = Venue.last

        expect(venue.name).not_to be_empty
        expect(venue.slug).not_to be_empty
        expect(venue.postal_code).not_to be_empty
        expect(venue.owner_name).not_to be_empty
        expect(venue.owner_email).not_to be_empty
        expect(venue.owner_phone).not_to be_empty

        # sets submitter to the user who submitted
        # the registration form
        expect(venue.submitter).to eq user

        # only the required attributes were submitted
        expect(venue.street_address).to eq nil
        expect(venue.city).to eq nil
        expect(venue.state).to eq nil
        expect(venue.phone).to eq nil
        expect(venue.website).to eq nil
        expect(venue.hours_of_operation).to eq nil
      end
    end
  end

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
