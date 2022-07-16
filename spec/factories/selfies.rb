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
  end
end
