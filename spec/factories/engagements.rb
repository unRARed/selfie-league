# == Schema Information
#
# Table name: engagements
#
#  id              :bigint           not null, primary key
#  engageable_type :string           not null
#  engageable_id   :bigint           not null
#  user_id         :bigint           not null
#  kind            :string           default("like"), not null
#  created_at      :datetime         not null
#  updated_at      :datetime         not null
#
# Indexes
#
#  index_engagements_on_engageable  (engageable_type,engageable_id)
#  index_engagements_on_user_id     (user_id)
#
FactoryBot.define do
  factory :engagement do
    kind { Engagement::KINDS.sample }
    user

    factory :score_like, traits: [:like] do
      association :engageable, :factory => :score
    end

    factory :score_flag, traits: [:flag] do
      association :engageable, :factory => :score
    end
  end

  trait :like do
    kind { 'like' }
  end

  trait :flag do
    kind { 'flag' }
  end
end
