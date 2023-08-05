require "rails_helper"

RSpec.feature "Submit Selfie", :type => :feature do
  let!(:user) { create :user }

  it "User creates a new selfie", js: true do
    sign_in user
    visit "/selfies/new"

    expect(page).to have_text("Snap a Selfie")
    pending
    fail
    # NOTE: can't get past here due to the webcam access requiring
    #       a secure connection
    click_button "Snap"
    click_button "Send it"
    page.find('.c-alert', visible: true)
    expect(page).to have_text("submitted successfully!")
  end

  it "User submits a selfie for publication consideration", js: true do
    venue = create :venue
    title = create :title
    selfie = create :selfie, :with_blob_photo, user: user
    sign_in user
    visit "/selfies/mine"
    page.find('.c-score--selfie').click

    # TODO: flakey test - seed 27103
    page.find(".new_score")
    within(".new_score") do
      fill_in "Value", with: 8675309
      select(venue.name, from: "Venue")
      select(title.name, from: "Title")
      click_button "Submit Score"
    end
    expect(page).to have_content "Submitted for Publication"
    expect(Score.last.recognition).not_to be_empty
    expect(Score.arrived).not_to include selfie.score
    expect(Score.selected).not_to include selfie.score
    expect(Score.curated).to include selfie.score
  end
end
