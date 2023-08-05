require 'rails_helper'

RSpec.describe ApplicationPolicy, type: :policy do
  subject { described_class.new(user, some_record) }

  let(:some_record) { create([:venue, :title].sample) }
  let(:default_actions) do
    [
      :index,
      :show,
      :create,
      :new,
      :update,
      :edit,
      :destroy,
    ]
  end

  context "visitor" do
    let(:user) { nil }

    it { is_expected.to(forbid_actions(default_actions)) }
  end

  context "user" do
    let(:user) { create :user, profile: nil }

    it { is_expected.to(forbid_actions(default_actions)) }
  end

  context "user with profile" do
    let(:user) { create :user }

    it { is_expected.to(forbid_actions(default_actions)) }
  end

  context "admin user missing profile" do
    let(:user) { create :user, :admin, profile: nil }

    it { is_expected.to(forbid_actions(default_actions)) }
  end

  context "admin user" do
    let(:user) { create :user, :admin }

    it { is_expected.to(forbid_actions(default_actions)) }
  end
end
