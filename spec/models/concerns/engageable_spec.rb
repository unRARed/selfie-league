shared_examples "engageable" do
  it { is_expected.to have_many(:engagements) }

  Engagement::KINDS.each do |kind|
    it { is_expected.to have_many(kind.to_s.pluralize.to_sym) }
  end
end
