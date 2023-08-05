module Stampable
  extend ActiveSupport::Concern

  included do
    before_validation :upcase_identity

  private

    def upcase_identity
      [:initials, :long_name].each do |identity|
        if self.try(identity)&.present?
          self[identity] = self.send(identity).upcase
        end
      end
    end
  end
end
