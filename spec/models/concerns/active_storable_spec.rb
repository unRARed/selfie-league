require 'rails_helper'

RSpec.configure do |config|
  config.before(:all) {
    ActiveRecord::Base.connection.execute("
      CREATE TABLE IF NOT EXISTS concerns (
        id serial NOT NULL,
        PRIMARY KEY (id)
      );
    ")
  }
end

class ConcernedModel < ApplicationRecord
  # need real table to represent
  self.table_name = 'concerns'

  has_one_base64_attached :as_id
  include ActiveStorable
end

RSpec.describe ActiveStorable do
  describe :attachment_missing? do
    it 'returns true if given :attr is not present' do
      instance = ConcernedModel.new
      expect(
        instance.attachment_missing?('as_id')
      ).to eq true
    end

    it 'returns false if given :attr is present' do
      instance = ConcernedModel.new
      attach_active_storage_to(instance)

      expect(
        instance.attachment_missing?('as_id')
      ).to eq false
    end
  end

  describe :fit do
    context "when active storage is missing" do
      it 'returns nil' do
        instance = ConcernedModel.new
        instance.save

        expect(
          instance.fit('as_id', width: 200)
        ).to eq nil
      end
    end

    it 'returns optimized active storage variant' do
      instance = ConcernedModel.new
      instance.save
      attach_active_storage_to(instance)

      variant = instance.fit('as_id')
      variant_metadata = variant.
        variation.transformations

      expect(variant).to be_a_kind_of(
        ActiveStorage::VariantWithRecord
      )
      expect(variant_metadata[:quality]).to eq 80
      expect(variant_metadata[:auto_orient]).to eq true
      expect(variant_metadata[:gravity]).to eq "center"
      expect(variant_metadata[:brightness_contrast])
        .to eq "-2x10"
      expect(variant_metadata[:modulate])
        .to eq "100,85,100"
      expect(variant_metadata[:sharpen])
        .to eq "0.4"
    end

    it 'crops variant to given dimensions' do
      instance = ConcernedModel.new
      instance.save
      attach_active_storage_to(instance)

      variant_metadata = instance.fit('as_id',
        width: 10, height: 10, crop: true
      ).variation.transformations
      expect(variant_metadata[:crop]).to eq "10x10+0+0"
    end

    it 'adds 10% padding around variant' do
      instance = ConcernedModel.new
      instance.save
      attach_active_storage_to(instance)

      variant_metadata = instance.fit('as_id',
        width: 10, height: 10, contain: true
      ).variation.transformations

      expect(variant_metadata[:resize]).to eq "9x9"
      expect(variant_metadata[:extent]).to eq "10x10"
    end
  end

private

  def attach_active_storage_to(instance)
    instance.as_id.attach(
      io: File.open(Rails.root.
        join("spec", "support",
          "evidence-example-1.jpg"
        )
      ),
      filename: "evidence-example-1.jpg",
      content_type: "image/jpeg"
    )
  end
end

