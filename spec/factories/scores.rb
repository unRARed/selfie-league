FactoryBot.define do
  factory :score do
    value { 1 }
    title { "MyString" }
    venue { "MyString" }
    is_public { false }
  end
end
