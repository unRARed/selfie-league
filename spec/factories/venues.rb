FactoryBot.define do
  factory :venue do
		sequence(:name) { |n| "The Racket #{n}" }
    owner_name { Faker::Name.unique.name }
    owner_phone { Faker::PhoneNumber.phone_number }
    sequence(:owner_email) { |n| "user#{n}@example.com" }
    postal_code { Faker::Address.zip_code }
  end
  # sequence(:venue) { |n|
  #   ["The Racket", "Ryan’s Basement", "1up Gaming Lounge"].sample + n.to_s
  # }
  trait :complete do
    street_address { Faker::Address.street_address }
    city { Faker::Address.city }
    state { Faker::Address.state }
    phone { Faker::PhoneNumber.phone_number }
    website { Faker::Internet.url }
    hours_of_operation { Faker::Lorem.sentence }
  end
end
