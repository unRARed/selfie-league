require 'rails_helper'

RSpec.describe GenerateScoreEvidenceVariantsJob, type: :job do
  describe :perform do
    it "pregenerates variants for a faster client" do
      score = create :arrived_score, :with_blob_evidence
      expect(ActiveStorage::Blob.count).to eq 1
      expect{
        GenerateScoreEvidenceVariantsJob.
          perform_now(records: Score.arrived)
      }.to change(ActiveStorage::Blob, :count).by(1)
      expect(ActiveStorage::Blob.count).to eq 2
    end

    it "does not create duplicates" do
      score = create :arrived_score, :with_blob_evidence
      GenerateScoreEvidenceVariantsJob.perform_now(records: Score.arrived)

      expect(ActiveStorage::Blob.count).to eq 2
      expect{
        GenerateScoreEvidenceVariantsJob.
          perform_now(records: Score.arrived)
      }.not_to change(ActiveStorage::Blob, :count)
      expect(ActiveStorage::Blob.count).to eq 2
    end
  end
end
