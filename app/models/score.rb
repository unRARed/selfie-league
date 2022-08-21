class Score < ApplicationRecord
  include ScoreParts::Association
  include ScoreParts::Validation
  include ScoreParts::Scope
  include ScoreParts::Hook
  include ActiveStorable
  include Engageable
  include Stampable

  # after_save_commit {
  #   # puts "time diff", (created_at - Time.current).abs.to_s
  #   if (created_at - Time.current).abs < 30
  #     broadcast_replace_to(:curation_index)
  #   end
  # }
  # after_save_commit { broadcast_replace_to :curation_index }
  # after_update_commit { broadcast_replace_to :curation_index }
  after_destroy_commit { broadcast_remove_to :curation_index }

  accepts_nested_attributes_for :velma, reject_if: :all_blank

  def evidence_thumb(size)
    if (variant = fit('evidence', width: size, height: size, crop: true))
      return variant
    end
    evidence
  end

  def recognition
   if field = self.send(recognition_field)
     return field
   end
   # return profile.username if profile.present? && is_title_long?
   # return profile.initials if profile.present?
   "???"
  end

  def recognition_field
    return :initials unless is_title_long?
    :long_name
  end

  def is_title_long?
    title&.is_long_name?
  end

  def formatted_value
    return "0" unless value
    ActiveSupport::NumberHelper.number_to_delimited(value)
  end

  def is_published?
    Score.published.include? self
  end

  def is_submitted?
    Score.submitted.include? self
  end

  def is_curated?
    Score.curated.include? self
  end
end
