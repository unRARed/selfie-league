require 'open3'

class IgnoreScoresJob < ApplicationJob
  queue_as :default

  # NOTE: Nearly identical photos with slightly different
  #       lighting capable of registering a diff of 3000-something,
  #       so we probably need to restrict ignoring evidence to
  #       VERY CLEARLY different/bad scores (game turned off, image
  #       distorted or blurred due to shutter issue, etc.)
  SIMILAR_MIN_THRESHOLD = 4000

  def perform(*args)
    records_from(args).find_each do |score|
      begin
        Rails.logger.info "#{self.class}: Running."
        return if score.is_processed
        return unless score.title.present? && score.venue.present?
        query = Score.ignorable.
          where(title: score.title, venue: score.venue)
        return unless query.any?


        Rails.logger.info "#{self.class}: " \
          "Comparing against indicated 'ignorable' scores."
        others_sampling = query.sample(3)
        score.evidence.blob.open do |subject|
          others_sampling.each do |ignorable_example|
            ignorable_example.evidence.blob.open do |file|
              _, diff, _ = Open3.capture3(
                "compare -metric RMSE #{subject.path} #{file.path} /dev/null"
              )
              diff = diff.to_i
              Rails.logger.info "#{score.evidence.filename} to " \
                "#{ignorable_example.evidence.filename}: #{diff}"

              is_similar = diff < SIMILAR_MIN_THRESHOLD && diff > 0

              if is_similar
                score.update! is_ignored: true
                Rails.logger.info "#{self.class}: " \
                  "Ignored similar evidence to indicated ignorable score."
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
