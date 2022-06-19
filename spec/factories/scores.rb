FactoryBot.define do
  filename = "evidence-example-#{[1,2,3].sample}.jpg"

  trait :public do
    is_approved { true }
  end

  trait :claimed do
    profile
  end

  trait :assigned do
    initials { Faker::Name.initials }
  end

  trait :curated do
    value { (100..1000).to_a.sample * 18260 }

    title
    venue
  end

  trait :with_velma do
    velma
  end

  # Data missing the metadata (as Velma payload arrives)
  trait :submitted do
    evidence {
      { data: Base64.strict_encode64(File.open(Rails.root.
          join('spec', 'support', filename)).read) }
    }
  end


  factory :score do
    # trying to set as base64 works for
    # seeding but fails with testing
    after(:build) do |score|
      score.evidence.attach(
        io: File.open(Rails.root.
          join('spec', 'support', filename)
        ),
        filename: "#{SecureRandom.uuid}_#{filename}",
        content_type: "image/jpeg"
      )
    end

    factory :published_score, traits: [:public, :curated, :claimed]
  end
end
