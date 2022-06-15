class Score < ApplicationRecord
  has_one_base64_attached :evidence
  include ActiveStorable

  # TODO: if we add selfies directly to scores...
  #       has_one_base64_attached :selfie

  belongs_to :profile, optional: true
  belongs_to :venue, optional: true
  belongs_to :title, optional: true
  belongs_to :velma, optional: true

  before_validation :init_from_velma

  after_save_commit {
    # puts "time diff", (created_at - Time.current).abs.to_s
    if (created_at - Time.current).abs < 30
      broadcast_prepend_to(:curation_index)
    end
  }
  after_update_commit { broadcast_replace_to :curation_index }
  after_destroy_commit { broadcast_remove_to :curation_index }

  accepts_nested_attributes_for :velma,
    reject_if: :all_blank

  scope :published, -> {
    with_attached_evidence.
      where(is_public: true).
      where.not(value: nil).
      where.not(title: nil).
      where.not(venue: nil).
      where.not(profile: nil).
      order("value DESC")
  }

  scope :at_venue, -> (venue_slug) {
    published.
      joins(:venue).
      where("venues.slug = ?", venue_slug)
  }

  def evidence_thumb(size)
    if (variant = fit('evidence', width: size, height: size, crop: true))
      return variant
    end
    evidence
  end

private

  def init_from_velma
    return unless new_record?
    return unless velma.present?
    self.title = velma.title
    self.venue = velma.venue
  end
end
