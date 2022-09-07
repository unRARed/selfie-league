require "rails_helper"

RSpec.feature "Log in", :type => :feature do
  it "Visitor logs into existing account", js: true do
    user = create(:user)
    visit "/users/sign_in"

    expect(page).not_to have_content "My Account"

    within("#new_user") do
      fill_in "Email", with: user.email
      fill_in "Password", with: user.password
      click_button "Sign in"
    end
    page.find(".c-alert--notice.c-alert--toast")

    expect(page).to have_content "Signed in successfully."
    expect(page).to have_content "My Account"
  end
end
