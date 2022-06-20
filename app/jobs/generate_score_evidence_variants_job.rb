class GenerateScoreEvidenceVariantsJob < ApplicationJob
  queue_as :default

  def perform(*args)
    Score.submitted.find_each do |score|
      next unless score.evidence.attached?
      score.evidence_thumb(300)
    end
  end
end
