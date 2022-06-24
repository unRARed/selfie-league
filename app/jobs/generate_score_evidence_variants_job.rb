class GenerateScoreEvidenceVariantsJob < ApplicationJob
  queue_as :default

  def perform(*args)
    Score.arrived.find_each do |score|
      return if score.is_processed
      next unless score.evidence.attached?

      score.evidence_thumb(300)
    end
  end
end
