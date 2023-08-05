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
class Engagement < ApplicationRecord
  # include Engageable # TODO: vouch for claims
  belongs_to :engageable, polymorphic: true,
    :foreign_key => :engageable_id,
    :inverse_of => :engagements
  belongs_to :user
  # belongs_to :score,

  # maybe add "like" later?
  KINDS = %i[claim vouch dispute flag].freeze

  # only 1 of each KIND of engagement allowed for the record and user
  validates :kind, uniqueness: { scope: %i[engageable_id user_id] }
end
