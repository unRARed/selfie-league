class ApplicationJob < ActiveJob::Base
  # Automatically retry jobs that encountered a deadlock
  retry_on ActiveRecord::Deadlocked

  # Most jobs are safe to ignore if the underlying records are no longer available
  # discard_on ActiveJob::DeserializationError

  def batch(args)
    return nil unless args.length
    args[0][:batch]
  end

  def records_from(args)
    unless args[0] && args[0][:records]
      raise(ArgumentError, ':records option is required')
    end
    args[0][:records]
  end
end
