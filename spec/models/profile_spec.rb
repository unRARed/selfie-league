require 'rails_helper'

RSpec.describe Profile, type: :model do
  subject { build :profile }

  context :instance_methods do
    describe :identifier do
      it "returns concatenation of username and initials" do
        subject.username = "SomePlayer"
        subject.initials = "SP"
        expect(subject.identifier).to eq "SomePlayer (SP)"
      end

      it "returns username if missing initials" do
        subject.initials = nil
        subject.username = "SomePlayer"
        expect(subject.identifier).to eq subject.username
      end

      it "returns initials if missing username" do
        subject.username = nil
        subject.initials = "SP"
        expect(subject.identifier).to eq subject.initials
      end

      it "returns 'Unknown' if record has neither username or initials" do
        subject.username = nil
        subject.initials = nil
        expect(subject.identifier).to eq "Unknown"
      end
    end
  end
end
