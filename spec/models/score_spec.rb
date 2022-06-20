require 'rails_helper'

RSpec.describe Score, type: :model do
  context :instance_methods do
    describe :evidence_thumb do
      context "when fit fails to create the variant" do
        it "returns the original asset" do
          score = create :score, :with_blob_evidence, value: 1
          asset_path = ActiveStorage::Service::DiskService.
            new(root: Rails.root.to_s + '/tmp/storage/').
            send(:path_for, score.evidence.blob.key)

          # simulate that the original asset can't be found
          File.delete(asset_path)
          result = score.evidence_thumb(200)

          expect(result).not_to be_a_kind_of(
            ActiveStorage::VariantWithRecord
          )
          expect(result).to be_a_kind_of(
            ActiveStorageSupport::Base64One
          )
        end
      end

      it "leverages active_storable#fit for square variant of given :size" do
        score = create :score, :with_blob_evidence, value: 1

        result = score.evidence_thumb(200)

        expect(result).to be_a_kind_of(
          ActiveStorage::VariantWithRecord
        )
        expect(
          result.variation.transformations[:crop]
        ).to eq "200x200+0+0"
      end
    end

    describe :initials do
      context "with associated profile" do
        it "returns the initials saved on the profile record" do
          score = create :score, :claimed, :with_blob_evidence

          expect(score.initials).to eq score.profile.initials
        end
      end

      it "returns the initials saved to the record" do
        score = build :score, :curated

        expect(score.initials).to eq score.initials
      end
    end

    describe :formatted_value do
      it "returns the string '0' when value unset" do
        score = build :score
        expect(score.formatted_value).to eq "0"
      end

      it "returns the value formatted with commas" do
        score = build :published_score

        expect(score.formatted_value).to include ","
        expect(score.formatted_value.tr(',', '').to_i).to eq score.value
      end
    end

    describe :is_published? do
      it "returns true if score includes in :published SQL scope" do
        curated_score = create :score, :curated, :with_blob_evidence
        published_score = create :published_score

        expect(curated_score.is_published?).to eq false
        expect(published_score.is_published?).to eq true
      end
    end
  end

  context :scopes do
    describe :published do
      it "contains fully curated, approved scores" do
        score = create :score
        expect(Score.published).not_to include score
        score.update is_selected: true
        expect(Score.published).not_to include score
        score.update initials: 'RAR'
        expect(Score.published).not_to include score
        score.update value: 123456
        expect(Score.published).not_to include score
        score.create_title attributes_for(:title)
        score.save
        expect(Score.published).not_to include score
        score.create_venue attributes_for(:venue)
        score.save
        expect(Score.published).not_to include score

        score.update is_approved: true
        expect(Score.published).to include score
      end
    end

    describe :curated do
      it "contains pending, curated scores" do
        score = create :score
        expect(Score.curated).not_to include score
        score.update is_selected: true
        expect(Score.curated).not_to include score
        score.update initials: 'RAR'
        expect(Score.curated).not_to include score
        score.update value: 123456
        expect(Score.curated).not_to include score
        score.create_title attributes_for(:title)
        score.save
        expect(Score.curated).not_to include score

        score.create_venue attributes_for(:venue)
        score.save
        expect(Score.curated).to include score
      end
    end

    describe :assigned do
      it "contains pending, curated, assigned scores" do
        score = create :score
        expect(Score.assigned).not_to include score
        score.update is_selected: true
        expect(Score.assigned).not_to include score
        score.update value: 123456
        expect(Score.assigned).not_to include score
        score.create_title attributes_for(:title)
        score.save
        expect(Score.assigned).not_to include score
        score.create_venue attributes_for(:venue)
        score.save
        expect(Score.assigned).not_to include score

        # admin can set initials on a score - does
        # not make the score "assigned"
        score.update initials: 'RAR'
        expect(Score.assigned).not_to include score

        score.create_profile attributes_for(:profile)
        score.save
        expect(Score.assigned).to include score
      end
    end
  end

  context :hooks do
    context :before_validation do
      describe :init_from_velma do
        it "presets the title and/or venue per the associated velma" do
          score = build :score
          velma = create :velma
          score_with_velma = build :score, velma: velma

          expect(score.title).to eq nil
          expect(score.venue).to eq nil
          expect{score_with_velma.valid?}.
            to change{score_with_velma.title}.
            and change{score_with_velma.venue}
          expect{score.valid?}.not_to change{score.title}
          expect{score.valid?}.not_to change{score.venue}
        end
      end

      describe :sanitize_initials do
        it "converts initials to upcase, max 3 chars"
      end
    end
  end
end
