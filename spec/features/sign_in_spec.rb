require "rails_helper"

RSpec.feature "Sign in", :type => :feature do
  let(:user) { create :user }

  it "Visitor signs in with existing account", js: true do
    visit "/users/sign_in"

    within("#new_user") do
      fill_in "Email", with: user.email
      fill_in "Password", with: user.password
      click_button "Sign in"
    end

    expect(page).to have_content "Signed in successfully."
  end
end
