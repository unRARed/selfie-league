class GenerateScoreEvidenceVariantsJob < ApplicationJob
  queue_as :default

  def perform(*args)
    Score.submitted.find_each do |score|
      score.evidence_thumb(300).processed
    end
  end
end
