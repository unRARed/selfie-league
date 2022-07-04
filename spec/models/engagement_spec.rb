require "rails_helper"

RSpec.describe Engagement, :type => :model do
  it { is_expected.to have_db_column(:engageable_id).of_type(:integer) }
  it { is_expected.to have_db_column(:engageable_type).of_type(:string) }

  it { is_expected.to belong_to(:engageable) }
end
