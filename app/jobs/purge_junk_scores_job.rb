class PurgeJunkScoresJob < ApplicationJob
  queue_as :default

  def perform(*args)
    (Score.abandoned + Score.stale).each do |score|
      score.destroy!
    end
  end
end
