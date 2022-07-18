require 'rails_helper'

RSpec.describe "Selfies", type: :request do
  context :user_actions do
    before(:each) { sign_in create(:user) }

    describe :mine do
      it "returns index of user's selfies" do
        get my_selfies_url

        expect(response.body).to include "My Selfies"
        expect(response).to have_http_status(:success)
      end
    end

    describe :new do
      it "returns selected scores for curation" do
        get new_selfie_url

        expect(response.body).to include "Snap a Selfie"
        expect(response).to have_http_status(:success)
      end
    end

    describe :create do
      it "creates a new selfie record" do
        expect{
          post selfies_url({
            params: {
              selfie: attributes_for(:selfie, :with_base64_photo)
            }
          })
        }.to change(Selfie, :count).by(1)

        expect(response).to have_http_status(302)
      end
    end
  end
end
