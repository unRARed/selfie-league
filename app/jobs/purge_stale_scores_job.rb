class PurgeStaleScoresJob < ApplicationJob
  queue_as :default

  def perform(*args)
    Score.ignored.destroy_all
    Score.stale.destroy_all
  end
end
