FactoryBot.define do
  factory :title do
    color { Faker::Color.hex_color }
    is_long_name { [true, false].sample }
		sequence(:name) { |n|
      ["Demolition Man", "Family Guy", "Game of Thrones"].sample + n.to_s
    }
    manufacturer_name { 'Bally/Williams' }

    after :build do |title|
      title.acronym = title.name.split(/ |-/).map(&:first).join.upcase
    end
  end
end
