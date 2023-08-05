require 'rails_helper'

RSpec.describe Venue, type: :model do
  context :hooks do
    describe :ensure_slug do
      it "sets the slug to parameterized version of venue :name" do
        venue = build :venue, name: "Totally Awesome Venue"

        venue.save

        expect(venue.slug).to eq "totally-awesome-venue"
      end

      it "doesn't change an existing value" do
        venue = build :venue,
          name: "Totally Rad Venue",
          slug: "some-existing-value"

        venue.save

        expect(venue.slug).not_to eq "totally-rad-venue"
      end
    end
  end
end

