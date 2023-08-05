FactoryBot.define do
  factory :residency do
    is_current { true }

    title
    venue

    factory :vacated_residency do
      is_current { false }
    end
  end
end
