require "rails_helper"

RSpec.feature "Curate score", :type => :feature do
  let!(:score) { create :submitted_score }

  it "transitions a score from submitted to curated", js: true do
    sign_in create(:user)

    # select the score
    visit submitted_scores_path
    click_button "Select for Inspection"


    # can inspect/update it
    pending
    fail

    visit selected_scores_path
    find(".c-score--show")
    find(".u-absolute-layer").click
    # save_and_open_page
    # byebug
    within(find(".c-score--form")) do
      fill_in :score_value, with: 8675309
      click_button "Update"
    end
  end
end
