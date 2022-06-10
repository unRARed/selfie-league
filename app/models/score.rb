class Score < ApplicationRecord
  has_one_base64_attached :evidence
  include ActiveStorable

  # TODO: if we add selfies directly to scores...
  #       has_one_base64_attached :selfie

  belongs_to :profile, optional: true

  scope :published, -> {
    where(is_public: true).
      where.not(value: nil).
      where.not(title: nil).
      where.not(venue: nil).
      where.not(profile: nil).
      order("value DESC")
  }
end
