require 'rails_helper'

RSpec.describe ProfilePolicy, type: :policy do
  subject { described_class.new(user, profile) }

  let(:profile) { create :profile, user: user }
  let(:common_actions) do
    [
      :edit,
      :update,
    ]
  end

  context "visitor" do
    let(:user) { nil }
    # profile requires a user, so nil will fail validation
    let(:profile) { create :profile }

    it { is_expected.to(forbid_actions(common_actions)) }
  end

  context "user missing profile" do
    let(:user) { create :user, profile: nil }

    it { is_expected.to(permit_actions(common_actions)) }
  end

  context "user with profile" do
    let(:user) { create :user }

    it { is_expected.to(permit_actions(common_actions)) }
  end

  context "admin user missing profile" do
    let(:user) { create :user, :admin, profile: nil }

    it { is_expected.to(permit_actions(common_actions)) }
  end
end
