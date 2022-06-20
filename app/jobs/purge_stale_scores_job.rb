class PurgeStaleScoresJob < ApplicationJob
  queue_as :default

  def perform(*args)
    Score.stale.destroy_all
  end
end
