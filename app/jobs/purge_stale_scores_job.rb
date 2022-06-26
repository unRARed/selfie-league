class PurgeStaleScoresJob < ApplicationJob
  queue_as :default

  def perform(*args)
    (Score.ignored + Score.stale).each do |score|
      score.destroy!
    end
  end
end
