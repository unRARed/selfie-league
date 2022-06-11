class Score < ApplicationRecord
  has_one_base64_attached :evidence
  include ActiveStorable

  # TODO: if we add selfies directly to scores...
  #       has_one_base64_attached :selfie

  belongs_to :profile, optional: true

  after_create_commit { broadcast_prepend_to :curation_index,
    partial: 'scores/evidence',
    locals: { score: self },
    target: "score_#{id}"
  }
  after_destroy_commit { broadcast_remove_to :curation_index }

  scope :published, -> {
    where(is_public: true).
      where.not(value: nil).
      where.not(title: nil).
      where.not(venue: nil).
      where.not(profile: nil).
      order("value DESC")
  }
end
