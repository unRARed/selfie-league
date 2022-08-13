require "rails_helper"

RSpec.feature "Resolve score claim", :type => :feature do
  let!(:claimee) { create :user, profile: create(:profile) }
  let!(:score) { create :submitted_score }

  it "accepts a claim, assigning claimee's profile to score", js: true do
    expect(Score.claimable).to include(score)

    sign_in create(:user, :admin)

    create :score_claim, engageable: score, user: claimee
    expect(Score.claimable).not_to include(score)

    # see all pending claims
    visit claim_admin_scores_path
    find(".c-score--pending-claim")
    click_button "Yay"
    expect(page).to have_content(
      "Claim from #{claimee.profile.identifier} has been accepted."
    )
    score.reload
    expect(score.profile).to eq claimee.profile
    expect(score.claims).to be_empty
  end

  it "denies a claim, making score claimable again", js: true do
    expect(Score.claimable).to include(score)

    sign_in create(:user, :admin)

    create :score_claim, engageable: score, user: claimee
    expect(Score.claimable).not_to include(score)

    # see all pending claims
    visit claim_admin_scores_path
    find(".c-score--pending-claim")
    click_button "Nay"
    expect(page).to have_content(
      "Claim from #{claimee.profile.identifier} has been denied."
    )
    score.reload
    expect(score.profile).not_to eq claimee.profile
    expect(score.claims).to be_empty
    expect(Score.claimable).to include(score)
  end
end
