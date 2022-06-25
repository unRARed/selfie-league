class ElevateScoresJob < ApplicationJob
  queue_as :default

  # Shadow diffs were between 1600 and 2700 so
  # use 3000 as a starting magic number
  SIMILAR_MIN_THRESHOLD = 3000
  # three similar "game over" screens diffed at
  # the lowest of 1600 on Shadow
  SAME_MAX_THRESHOLD = 1500

  def perform(*args)
    Score.arrived.find_each do |score|
      begin
        return if score.is_processed
        return unless score.title.present? && score.venue.present?

        query = Score.published.where(title: score.title, venue: score.venue)
        return unless query.any?

        others_sampling = query.sample(3)

        score.evidence.blob.open do |subject|
          others_sampling.each do |other_score|
            other_score.evidence.blob.open do |file|
              _, diff, _ = Open3.capture3(
                "compare -metric RMSE \
                  #{subject.path} #{file.path} /dev/null"
              )
              diff = diff.to_i
              puts "#{score.evidence.filename} to #{other_score.evidence.filename}: #{diff}"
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
      end
    end
  end
end
