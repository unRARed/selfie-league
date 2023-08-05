# == Schema Information
#
# Table name: engagements
#
#  id              :bigint           not null, primary key
#  engageable_type :string           not null
#  engageable_id   :bigint           not null
#  user_id         :bigint           not null
#  kind            :string           default("claim"), not null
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

    factory :score_claim, traits: [:claim] do
      association :engageable, :factory => :score
    end

    factory :score_dispute, traits: [:dispute] do
      association :engageable, :factory => :score
    end

    factory :score_vouch, traits: [:vouch] do
      association :engageable, :factory => :score
    end
  end

  trait :claim do
    kind { 'claim' }
  end

  trait :dispute do
    kind { 'dispute' }
  end

  trait :vouch do
    kind { 'vouch' }
  end
end
