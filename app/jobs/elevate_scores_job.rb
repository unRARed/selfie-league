require 'open3'

class ElevateScoresJob < ApplicationJob
  queue_as :default

  SIMILAR_MIN_THRESHOLD = 8000
  # if THIS similar, it's probably an snap of something we already have
  SAME_MAX_THRESHOLD = 2000

  def perform(*args)
    records_from(args).find_each do |score|
      begin
        return if score.is_processed
        return unless score.title.present? && score.venue.present?

        query = Score.published.
          where(title: score.title, venue: score.venue)
        return unless query.any?

        others_sampling = query.sample(3)

        score.evidence.blob.open do |subject|
          others_sampling.each do |other_score|
            other_score.evidence.blob.open do |file|
              _, diff, _ = Open3.capture3(
                "compare -metric AE -fuzz 50% \
                  #{subject.path} #{file.path} /dev/null"
              )
              diff = diff.to_i
              is_similar = diff < SIMILAR_MIN_THRESHOLD
              is_not_identical = diff > SAME_MAX_THRESHOLD

              if is_similar && is_not_identical
                score.update! is_elevated: true
                Rails.logger.info "Elevated similar evidence."
                break
              end
            end
          end
        end
      rescue IO::EINPROGRESSWaitWritable, Errno::ECONNREFUSED
        next
      rescue ActiveStorage::FileNotFoundError
        score.destroy!
      end
    end
  end
end
