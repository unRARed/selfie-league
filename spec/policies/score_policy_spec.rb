require 'rails_helper'

RSpec.describe ScorePolicy, type: :policy do
  subject { described_class.new(user, score) }

  let(:score) { create :score }
  let(:common_actions) do
    [
      :preview,
      :question,
      :claim,
      :select,
      :edit,
      :update,
      :submitted,
      :claimable,
      :questionable,
      :selected,
    ]
  end

  context "visitor" do
    let(:user) { nil }

    it { is_expected.to(permit_action(:show)) }
  end

  context "user" do
    let(:user) { create :user, profile: nil }

    it { is_expected.to(forbid_actions(common_actions)) }
  end

  context "user with profile" do
    let(:user) { create :user }

    it { is_expected.to(permit_actions(common_actions)) }
  end

  context "admin user missing profile" do
    let(:user) { create :user, :admin, profile: nil }

    it { is_expected.to(forbid_actions(common_actions)) }
  end

  context "admin user" do
    let(:user) { create :user, :admin }

    it { is_expected.to(permit_actions(common_actions)) }
  end
end
