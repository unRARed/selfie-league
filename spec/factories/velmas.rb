FactoryBot.define do
  factory :velma do
    mac { Faker::Internet.unique.mac_address }

    user
    title
    venue
  end
end
