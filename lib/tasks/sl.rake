namespace :sl do
  namespace :scores do
    desc "Runs all Score preprocessing jobs and indicates :is_processed"
    task preprocess: :environment do
      GenerateScoreEvidenceVariantsJob.perform_now
      PurgeJunkScoresJob.perform_now
      ElevateScoresJob.perform_now
      # needs more testing
      # IgnoreScoresJob.perform_now

      Score.arrived.update_all is_processed: true
    end
  end
end
