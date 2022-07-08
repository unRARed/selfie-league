require 'rails_helper'
require './spec/models/concerns/engageable_spec.rb'

RSpec.describe Score, type: :model do
  it_behaves_like "engageable"

  context :instance_methods do
    context :via_convern do
      let(:score) { create :score }
      let(:user) { create :user }
      let(:other_user) { create :user }

      describe "ENGAGEMENT_VALUE_for" do
        it "returns the engagement record for the :kind and :user" do
          score.engagements.create kind: "vouch", user: user

          expect(score.vouch_for(user)).to eq Engagement.last
        end
      end
    end

    describe :is_duplicate? do
      it "returns true if VERY similar evidence exists" do
        images = Dir.glob(
          Rails.root.join('spec', 'support', 'compare', '*.jpg')
        )
        scores = []
        images.each do |image_path|
          score = Score.new
          score.evidence.attach(
            io: File.open(image_path),
            filename: image_path.split('/').last
          )
          score.save
          scores << score
        end

        score = Score.new
        score.evidence.attach(
          io: File.open(Rails.root.
            join('spec', 'support', 'compare', 'evidence4.jpg')
          ),
          filename: "evidence1a.jpg"
        )
        score.save

        score.evidence.blob.open{|tempfile| puts tempfile.path }
        score.evidence.blob.open do |subject|
          scores.each do |other_score|
            other_score.evidence.blob.open do |file|
              _, diff, _ = Open3.capture3(
                "compare -metric RMSE \
                  #{subject.path} #{file.path} /dev/null"
              )
              diff = diff.to_i
              puts "#{score.evidence.filename} to #{other_score.evidence.filename}: #{diff}"
            end
          end
        end
        pending "TODO: refactor with job and find good diff averages"
        fail
      end
    end

    describe :evidence_thumb do
      context "when fit fails to create the variant" do
        it "returns the original asset" do
          score = create :score, :with_blob_evidence, value: 1
          asset_path = ActiveStorage::Service::DiskService.
            new(root: Rails.root.to_s + '/tmp/storage/').
            send(:path_for, score.evidence.blob.key)

          # simulate that the original asset can't be found
          File.delete(asset_path)
          result = score.evidence_thumb(1)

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

        result = score.evidence_thumb(1)

        expect(result).to be_a_kind_of(
          ActiveStorage::VariantWithRecord
        )
        expect(
          result.variation.transformations[:crop]
        ).to eq "1x1+0+0"
      end
    end

    describe :recognition do
      context "with associated profile" do
        it "returns the recognition saved on the profile record" do
          score = create :score, :claimed, :with_blob_evidence

          expect(score.recognition).to eq score.profile.initials
        end
      end

      it "returns the recognition saved to the record" do
        score = build :score, :recorded

        expect(score.recognition).to eq score.recognition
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
        recorded_score = create :score, :recorded, :with_blob_evidence
        published_score = create :published_score

        expect(recorded_score.is_published?).to eq false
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
