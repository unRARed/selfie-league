FactoryBot.define do
  factory :profile do
    initials { Faker::Name.initials }
    username { Faker::Internet.username[0..9] }

    trait :with_name do
      first_name { Faker::Name.first_name }
      last_name { Faker::Name.last_name }
    end

    trait :with_bio do
      bio { Faker::Lorem.paragraph(sentence_count: 5) }
    end

    trait :with_photo do
      after(:build) do |profile|
        # TODO: replace with actual photo / not score
        profile.photo.attach(
          io: File.open(Rails.root.
            join('spec', 'support', filename)
          ),
          filename: "#{SecureRandom.uuid}_#{filename}",
          content_type: "image/jpeg"
        )
      end
    end
  end
end
