require "rails_helper"

RSpec.feature "Publish curated score", :type => :feature do
  let!(:score) { create :curated_score }

  it "transitions a score from curated to published", js: true do
    sign_in create(:user, :admin)

    # Score displays on page with Curation metadata (vouches/disputes)
    visit curated_admin_scores_path
    find(".c-score--show")
    within(find(".c-score--show")) do
      expect(page).to have_content "Curation Status"
    end

    # Click to to access the form and change score meta
    find(".u-absolute-layer").click
    expect(page).not_to have_content "Curation Status"
    within(find(".c-score__form")) do
      fill_in :score_value, with: 8675309
      click_button "Update"
    end

    # turbo frame jumps back to status view per source_path param
    find(".c-score--show")
    expect(page).to have_content "Curation Status"

    # Access the form again and cancel making any changes
    find(".u-absolute-layer").click
    expect(page).not_to have_content "Curation Status"
    within(find(".c-score__form")) do
      click_link "Cancel"
    end

    # turbo frame still jumps back to status view
    find(".c-score--show")
    expect(page).to have_content "Curation Status"
  end
end
