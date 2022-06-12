FactoryBot.define do
  factory :venue do
		sequence(:name) { |n| "The Racket #{n}" }
  end
end
