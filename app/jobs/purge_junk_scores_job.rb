class PurgeJunkScoresJob < ApplicationJob
  queue_as :default

  def perform(*args)
    (Score.abandoned + Score.stale + Score.ignored).each do |score|
      score.destroy!
    end
  end
end
