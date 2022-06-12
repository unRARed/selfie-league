FactoryBot.define do
  factory :venue do
		sequence(:name) { |n| "The Racket #{n}" }
  end
  sequence(:venue) { |n|
    ["The Racket", "Ryan’s Basement", "1up Gaming Lounge"].sample + n.to_s
  }
end
