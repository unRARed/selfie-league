require 'rails_helper'

RSpec.describe SelfiePolicy, type: :policy do
  subject { described_class.new(user, selfie) }

  let(:selfie) { create :selfie, user: user }
  let(:common_actions) do
    [
      :new,
      :create,
      :mine,
    ]
  end

  context "visitor" do
    let(:user) { nil }
    # selfie requires a user, so nil will fail validation
    let(:selfie) { create :selfie }

    it { is_expected.to(forbid_actions(common_actions)) }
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
