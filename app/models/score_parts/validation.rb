module ScoreParts
  module Validation
    extend ActiveSupport::Concern

    included do
      validates :initials, :length => { :maximum => 3 },
        unless: -> { title&.is_long_name? }
      validates :long_name,
        :length => { :maximum => 10 },
        if: -> { title&.is_long_name? }

      validates :value, :title, :venue,
        presence: true, if: -> { is_approved? || selfie_id.present? }

      validates :value, uniqueness: {
          scope: [ :title_id, :venue_id, :initials ],
          message: 'has already been recorded for them on this Title'
        }, if: -> { value.present? }

      validates :value, uniqueness: {
          scope: [ :title_id, :venue_id, :long_name ],
          message: 'has already been recorded for them on this Title'
        }, if: -> { value.present? }

      validate :single_recognition_value
    end
  end
end
