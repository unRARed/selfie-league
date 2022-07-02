require "rails_helper"

RSpec.feature "Sign up", :type => :feature do
  it "Visitor signs up for an account", js: true do
    visit "/users/sign_up"
    within("#new_user") do
      fill_in "Email", with: 'some@email.com'
      fill_in "Password", with: 'password'
      fill_in "Password confirmation", with: 'password'
      expect{click_button "Sign up"}.to change(User, :count).by(1)
    end
  end
end
