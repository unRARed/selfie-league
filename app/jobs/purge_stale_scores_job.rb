class PurgeStaleScoresJob < ApplicationJob
  queue_as :default

  def perform(*args)
    begin
      Score.ignored.destroy_all
      Score.stale.destroy_all
    rescue IO::EINPROGRESSWaitWritable, Errno::ECONNREFUSED
      exit(0)
    end
  end
end
