class Score < ApplicationRecord
  has_one_base64_attached :evidence
  include ActiveStorable
  include Engageable

  # TODO: if we add selfies directly to scores...
  #       has_one_base64_attached :selfie

  belongs_to :profile, optional: true
  belongs_to :venue, optional: true
  belongs_to :title, optional: true
  belongs_to :velma, optional: true

  validates :initials, :length => { :maximum => 3 },
    unless: -> { title&.is_long_name? }
  validates :long_name,
    :length => { :maximum => 10 },
    if: -> { title&.is_long_name? }

  validates :value, :title, :venue,
    presence: true, if: -> { is_approved? }

  validates :value, uniqueness: {
      scope: [ :title_id, :venue_id, :initials ],
      message: 'has already been recorded for them on this Title'
    }, if: -> { value.present? }

  validates :value, uniqueness: {
      scope: [ :title_id, :venue_id, :long_name ],
      message: 'has already been recorded for them on this Title'
    }, if: -> { value.present? }

  validate :single_recognition_value

  before_validation :init_from_velma

  # after_save_commit {
  #   # puts "time diff", (created_at - Time.current).abs.to_s
  #   if (created_at - Time.current).abs < 30
  #     broadcast_replace_to(:curation_index)
  #   end
  # }
  # after_save_commit { broadcast_replace_to :curation_index }
  # after_update_commit { broadcast_replace_to :curation_index }
  after_destroy_commit { broadcast_remove_to :curation_index }

  accepts_nested_attributes_for :velma, reject_if: :all_blank

  scope :arrived, -> {
    with_attached_evidence.
      where(is_processed: false).
      # order of arrival - primarily used for the cron jobs
      order("scores.created_at ASC")
  }

  scope :claimable, -> {
    with_attached_evidence.
      where(is_processed: true).
      left_joins(:profile).
      where("profiles.id IS NULL").
      order("scores.created_at DESC")
  }

  scope :pending_claims, -> {
    with_attached_evidence.
      where(is_processed: true).
      eager_load(:claims).
      where("engagements.kind = ?", "claim").
      order("engagements.created_at DESC")
  }

  # STATE 1
  # These scores have arrived via the automation and contain
  # only the evidence and what can be determined upfront
  # per the associated velma.
  scope :submitted, -> {
    with_attached_evidence.
      where(is_processed: true).
      where(is_selected: false).
      where(is_ignored: false).
      order(Arel.sql("is_elevated = true DESC, scores.created_at DESC"))
  }

  # STATE 2
  # The community has "selected" these scores and now
  # need to see their values (points) and other metadata set.
  scope :selected, -> {
    with_attached_evidence.
      where(is_processed: true).
      where(is_selected: true).
      where("value IS NULL or title_id IS NULL or venue_id IS NULL").
      # is this right?
      left_joins(:profile).
      where("
        scores.initials IS NULL OR
        scores.initials IS NULL OR
          profiles.initials IS NULL
      ").
      order("scores.created_at DESC")
  }

  # STATE 3
  # The community has fully "curated" these scores and only
  # need to have an admin (or pragmatically via "vouches")
  # approve the scores for publishing.
  scope :curated, -> {
    with_attached_evidence.
      where(is_approved: false).
      where(is_processed: true).
      where(is_selected: true).
      left_joins(:profile).
      joins(:title).
      joins(:venue).
      where.not(value: nil).
      where("
        scores.initials IS NOT NULL OR
          scores.long_name IS NOT NULL OR
          profiles.initials IS NOT NULL
      ").
      order("scores.created_at DESC")
  }

  # STATE 4 (final)
  # These scores have been fully curated and approved.
  scope :published, -> {
    with_attached_evidence.
      where(is_approved: true).
      where(is_processed: true).
      where(is_selected: true).
      left_joins(:profile).
      joins(:title).
      joins(:venue).
      where.not(value: nil).
      where("
        scores.initials IS NOT NULL OR
          scores.long_name IS NOT NULL OR
          profiles.initials IS NOT NULL
      ").
      order("scores.value DESC")
  }

  # For use with PurgeStaleScoresJob
  scope :stale, -> {
    submitted.
      where("scores.created_at < ?", 8.hours.ago.utc)
  }

  # For use with PurgeStaleScoresJob
  scope :abandoned, -> {
    selected.
      where("scores.created_at < ?", 3.days.ago.utc)
  }

  # For use with IgnoreScoresJob
  scope :ignored, -> {
    with_attached_evidence.
      where(is_ignored: true)
  }

  # Scores that have not gone public yet and
  # have been directly assigned to profile
  scope :assigned, -> {
    curated.
      where.not(profile: nil).
      where(is_approved: false).
      order("scores.created_at DESC")
  }

  # Published scores tied to a particular venue
  scope :at_venue, -> (venue_slug) {
    published.
      joins(:venue).
      where("venues.slug = ?", venue_slug).
      reorder("scores.value DESC")
  }

  # Global leaderboard
  scope :leaderboard, -> {
    published.
      group("titles.name, scores.id").
      reorder("scores.value DESC")
  }

  def evidence_thumb(size)
    if (variant = fit('evidence', width: size, height: size, crop: true))
      return variant
    end
    evidence
  end

  def recognition
   if field = self[recognition_field]
     return field
   end
   # return profile.username if profile.present? && is_title_long?
   # return profile.initials if profile.present?
   "???"
  end

  def recognition_field
    return :initials unless is_title_long?
    :long_name
  end

  def is_title_long?
    title&.is_long_name?
  end

  def formatted_value
    return "0" unless value
    ActiveSupport::NumberHelper.number_to_delimited(value)
  end

  def is_published?
    Score.published.include? self
  end

  def is_submitted?
    Score.submitted.include? self
  end

  def is_curated?
    Score.curated.include? self
  end

private

  def single_recognition_value
    return unless initials.present? && long_name.present?
    errors.add(:base, "Can only set one of initials or long name.")
  end

  def init_from_velma
    return unless new_record?
    return unless velma.present?
    self.title = velma.title
    self.venue = velma.venue
  end
end
