require "rails_helper"

RSpec.feature "Submit Selfie", :type => :feature do
  it "User creates a new selfie", js: true do
    sign_in create(:user)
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
end
