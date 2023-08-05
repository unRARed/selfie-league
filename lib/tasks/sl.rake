namespace :sl do
  namespace :scores do
    desc "Runs all Score preprocessing jobs and indicates :is_processed"
    task preprocess: :environment do
      scores = Score.arrived.limit(100)

      GenerateScoreEvidenceVariantsJob.perform_now(records: scores)
      ElevateScoresJob.perform_now(records: scores)
      IgnoreScoresJob.perform_now(records: scores)
      scores.update_all is_processed: true

      PurgeJunkScoresJob.perform_now
    end
  end
end
