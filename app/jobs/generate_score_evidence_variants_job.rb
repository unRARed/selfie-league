class GenerateScoreEvidenceVariantsJob < ApplicationJob
  queue_as :default

  def perform(*args)
    Score.arrived.find_each do |score|
      next unless score.evidence.attached?
      score.evidence_thumb(300)
      score.update! is_processed: true
    end
  end
end
