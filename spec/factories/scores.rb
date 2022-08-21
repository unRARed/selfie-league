FactoryBot.define do
  filename = "evidence-example-#{[1,2,3].sample}.jpg"

  factory :score do
    is_processed { true }
    is_approved { false }

    # NOTE: For use with testing existing records
    trait :with_blob_evidence do
      # the after(:build) seems to assume some
      # base value and blows up in isolation
      value { Faker::Number.unique.number(digits: 8) }
      after(:build) do |score|
        score.evidence.attach(
          io: File.open(Rails.root.
            join('spec', 'support', filename)
          ),
          filename: "#{SecureRandom.uuid}_#{filename}",
          content_type: "image/jpeg"
        )
      end
    end

    # NOTE: For use with db/seeds
    trait :with_base64_evidence do
      evidence {
        { data: "data:image/jpeg;base64,#{Base64.strict_encode64(
          File.open(Rails.root.
            join('spec', 'support', filename)
          ).read
        )}" }
      }
    end

    # NOTE: For use with testing incoming data from velma
    trait :with_base64_evidence_from_velma do
      evidence {
        {
          data: Base64.strict_encode64(
            File.open(Rails.root.
              join('spec', 'support', filename)
            ).read
          )
        }
      }
    end

    trait :selected do
      is_selected { true }
    end

    trait :with_value do
      value { Faker::Number.unique.number(digits: 8) }
    end

    trait :public do
      is_approved { true }
    end

    trait :claimed do
      profile
    end

    trait :stamped do
      initials { Faker::Name.initials }
    end

    trait :recorded do
      value { Faker::Number.unique.number(digits: 8) }

      title
      venue
    end

    # candidate to match future scores with and ignore
    trait :ignorable do
      is_ignorable { true }
    end

    # score closely matched to ignorable score
    trait :ignored do
      is_ignored { true }
    end

    trait :with_velma do
      velma
    end

    factory :arrived_score do
      is_processed { false }
    end
    factory :submitted_score,
      traits: [ :with_blob_evidence ]
    factory :selected_score,
      traits: [
        :selected, :with_blob_evidence
      ]
    factory :curated_score,
      traits: [
        :selected, :stamped, :recorded, :with_blob_evidence
      ]
    factory :published_score,
      traits: [
        :selected, :stamped, :recorded, :public, :with_blob_evidence
      ]
  end
end
