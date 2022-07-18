FactoryBot.define do
  factory :selfie do
    user

    trait :with_blob_photo do
      after(:build) do |selfie|
        selfie.photo.attach(
          io: File.open(Rails.root.
            join('spec', 'support', filename)
          ),
          filename: "#{SecureRandom.uuid}_#{filename}",
          content_type: "image/jpeg"
        )
      end
    end

    # NOTE: For use with testing incoming data from velma
    trait :with_base64_photo do
      photo {
        "data:image/jpeg;base64,#{Base64.strict_encode64(
          File.open(Rails.root.join(
            'spec', 'support', 'evidence-example-1.jpg')
          ).read)}"
      }
    end
  end
end
