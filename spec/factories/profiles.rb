FactoryBot.define do
  factory :profile do
    initials { ("A".."Z").to_a.sample(3).join }

    trait :with_name do
      first_name { Faker::Name.first_name }
      last_name { Faker::Name.last_name }
    end

    trait :with_bio do
      bio { Faker::Lorem.paragraph(sentence_count: 5) }
    end
  end
end
