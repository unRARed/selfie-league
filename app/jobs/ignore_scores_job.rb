class IgnoreScoresJob < ApplicationJob
  queue_as :default

  SIMILAR_MIN_THRESHOLD = 2000

  def perform(*args)
    Score.arrived.find_each do |score|
      begin
        return if score.is_processed
        return unless score.title.present? && score.venue.present?

        query = Score.ignored.
          where(title: score.title, venue: score.venue)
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
              puts "#{score.evidence.filename} to " \
                "#{other_score.evidence.filename}: #{diff}"
              is_similar = diff < SIMILAR_MIN_THRESHOLD

              if is_similar
                score.update! is_ignored: true
                Rails.logger.info "Ignored similar evidence."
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
