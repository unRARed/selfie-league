FactoryBot.define do
  encoded = Base64.strict_encode64(File.open(
    Rails.root.join('spec', 'support', 'score-evidence.jpg')
  ).read)

  factory :score do
    value { 1921330 }
    sequence(:title) { |n| "Title ##{n}" }
    sequence(:venue) { |n| "Venue ##{n}" }
    is_public { true }
    evidence { { data: "data:image/jpeg;base64,#{encoded}" } }
  end
end
