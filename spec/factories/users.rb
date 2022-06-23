FactoryBot.define do
  factory :user do
    sequence(:email) { |n| "user#{n}@example.com" }
    password { "password" }
    confirmed_at { 1.second.ago }
  end

  trait :admin do
    is_admin { true }
  end
end
