FactoryBot.define do
  encoded = []
  3.times do |n|
    encoded << Base64.strict_encode64(File.open(
      Rails.root.join('spec', 'support', "evidence-example-#{n+1}.jpg")
    ).read)
  end

  factory :score do
    value { (100..1000).to_a.sample * 18260 }
    evidence { { data: "data:image/jpeg;base64,#{encoded.sample}" } }
    is_public { true }

    # associations
    velma
    title
    venue
  end

  trait :submitted do
    evidence { { data: encoded.sample } }
  end
end
