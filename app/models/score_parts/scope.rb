module ScoreParts
  module Scope
    extend ActiveSupport::Concern

    included do
      scope :arrived, -> {
        with_attached_evidence.
          # just arrived on the system
          where(is_processed: false).
          # selfie snaps are self-curated at submission time
          where(selfie_id: nil).
          # order of arrival - primarily used for the cron jobs
          order("scores.created_at ASC")
      }

      scope :claimable, -> {
        with_attached_evidence.
          # selfie snaps are pre-claimed during submission
          where(selfie_id: nil).
          where(is_processed: true).
          where(is_processed: true).
          left_joins(:profile).
          # BEGIN Existing claim for this score?
          joins("
            LEFT OUTER JOIN engagements as claims ON
              claims.engageable_type = 'Score' AND
              claims.engageable_id = scores.id AND
              claims.kind = 'claim'
          ").
          where("claims.id IS NULL").
          # END Existing claim for this score?
          where("profiles.id IS NULL").
          order("scores.created_at DESC")
      }

      scope :pending_claims, -> {
        with_attached_evidence.
          # selfie snaps are pre-claimed during submission
          where(selfie_id: nil).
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
          # selfie snaps are pre-claimed during submission
          where(selfie_id: nil).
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
          where("
            (value IS NULL OR title_id IS NULL OR venue_id IS NULL) OR
            (initials IS NULL AND long_name IS NULL)
          ").
          order("scores.created_at DESC")
      }

      # STATE 3
      # The community has fully "curated" these scores and only
      # need to have an admin (or pragmatically via "vouches")
      # approve the scores for publishing.
      scope :curated, -> {
        select("scores.*, COALESCE(vouches.count, 0) as vouch_count").
        with_attached_evidence.
          where(is_approved: false).
          # selfie-based scores don't need to be "processed"
          # and are not "selected". might still want to do
          # something more here if the performance isn't reasonable
          # where(is_processed: true).
          # where(is_selected: true).
          left_joins(:profile).
          joins("
            LEFT OUTER JOIN (
              SELECT COUNT(*) as count, engageable_id FROM engagements
              WHERE engagements.kind = 'vouch' AND
                engagements.engageable_type = 'Score'
              GROUP BY engageable_id
            ) as vouches ON
              vouches.engageable_id = scores.id
          ").
          joins(:title).
          joins(:venue).
          where.not(value: nil).
          where("
            scores.initials IS NOT NULL OR
              scores.long_name IS NOT NULL OR
              profiles.initials IS NOT NULL
          ").
          order("vouch_count DESC").
          order(Arel.sql("scores.selfie_id IS NOT NULL DESC")).
          order("scores.created_at DESC")
      }

      # STATE 4 (final)
      # These scores have been fully curated and approved.
      scope :published, -> {
        with_attached_evidence.
          where(is_approved: true).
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

      # Top scores for all games
      scope :champs, -> {
        published.
          joins("INNER JOIN (
              select
                id as score_id,
                value,
                row_number() over (
                  partition by title_id
                  order by value desc
                ) as row_number
              from scores
              where value IS NOT NULL
            ) as champs ON
              champs.score_id = scores.id AND
              row_number = 1
          ")
      }

      # Submitted with no action whatsoever after 8 hours
      # - For use with PurgeStaleScoresJob
      scope :stale, -> {
        submitted.
          where("scores.created_at < ?", 8.hours.ago.utc)
      }

      # Selected for curation, but not further
      # curated within the next 3 days
      # - For use with PurgeStaleScoresJob
      scope :abandoned, -> {
        selected.
          where("scores.created_at < ?", 3.days.ago.utc)
      }

      # Marked is_ignored when found similar to
      # "ignorable" candidate
      # - For use with PurgeStaleScoresJob
      scope :ignored, -> {
        with_attached_evidence.
          where(is_ignored: true).
          where(is_approved: false).
          where("scores.created_at < ?", 1.week.ago.utc)
      }

      # For use with IgnoreScoresJob
      scope :ignorable, -> {
        with_attached_evidence.
          where(is_ignorable: true)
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
    end
  end
end
