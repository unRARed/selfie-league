module ScoreParts
  module Hook
    extend ActiveSupport::Concern

    included do
      before_validation :init_from_velma,
        :handle_recognition

    private

      def init_from_velma
        return unless new_record?
        return unless velma.present?
        self.title = velma.title
        self.venue = velma.venue
      end

      def handle_recognition
        value = nil
        if initials_changed?
          value = initials
        elsif long_name_changed?
          value = long_name
        end
        return unless value

        self.send("#{recognition_field}=", value)
      end
    end
  end
end
