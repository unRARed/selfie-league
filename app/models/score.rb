class Score < ApplicationRecord
  has_one_base64_attached :evidence
  include ActiveStorable

  # TODO: if we add selfies directly to scores...
  #       has_one_base64_attached :selfie

  belongs_to :profile, optional: true
  belongs_to :venue, optional: true
  belongs_to :title, optional: true
  belongs_to :velma, optional: true

  validates :initials, :length => { :maximum => 3 }

  validates :value, :title, :venue,
    presence: true, if: -> { is_approved? }

  before_validation :init_from_velma

  # after_save_commit {
  #   # puts "time diff", (created_at - Time.current).abs.to_s
  #   if (created_at - Time.current).abs < 30
  #     broadcast_replace_to(:curation_index)
  #   end
  # }
  # after_save_commit { broadcast_replace_to :curation_index }
  # after_update_commit { broadcast_replace_to :curation_index }
  # after_destroy_commit { broadcast_remove_to :curation_index }

  accepts_nested_attributes_for :velma, reject_if: :all_blank

  scope :submitted, -> {
    with_attached_evidence.
      where("value IS NULL or title_id IS NULL or venue_id IS NULL").
      order("created_at DESC").
      limit(100)
  }

  scope :curated, -> {
    with_attached_evidence.
      left_joins(:profile).
      where.not(value: nil).
      where.not(title: nil).
      where.not(venue: nil).
      where(
        'scores.initials IS NOT NULL OR profiles.initials IS NOT NULL'
      ).
      order("scores.created_at DESC").
      limit(100)
  }

  scope :assigned, -> {
    curated.
      where.not(profile: nil).
      where(is_approved: false).
      order("scores.created_at DESC").
      limit(100)
  }

  scope :published, -> {
    curated.
      joins(:title).
      joins(:venue).
      joins(:profile).
      where(is_approved: true).
      order("scores.value DESC").
      limit(nil)
  }

  scope :at_venue, -> (venue_slug) {
    published.
      joins(:venue).
      where("venues.slug = ?", venue_slug)
  }

  scope :leaderboard, -> {
    published.
      group("titles.name, scores.id").
      order("titles.name ASC, scores.value DESC")
  }

  def evidence_thumb(size)
    if (variant = fit('evidence', width: size, height: size, crop: true))
      return variant
    end
    evidence
  end

  def initials
    return profile.initials if profile.present?
    self[:initials]
  end

  def formatted_value
    return "0" unless value
    ActiveSupport::NumberHelper.number_to_delimited(value)
  end

  def is_published?
    Score.published.include? self
  end

private

  def init_from_velma
    return unless new_record?
    return unless velma.present?
    self.title = velma.title
    self.venue = velma.venue
  end
end
