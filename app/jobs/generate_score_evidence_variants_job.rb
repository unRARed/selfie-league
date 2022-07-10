class GenerateScoreEvidenceVariantsJob < ApplicationJob
  queue_as :default

  def perform(*args)
    records_from(args).find_each do |score|
      begin
        return if score.is_processed
        next unless score.evidence.attached?

        score.evidence_thumb(300)
      rescue IO::EINPROGRESSWaitWritable, Errno::ECONNREFUSED
        next
      end
    end
  end
end
