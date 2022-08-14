module ScoreParts
  module Association
    extend ActiveSupport::Concern

    included do
      # TODO: if we add selfies directly to scores...
      #       has_one_base64_attached :selfie
      has_one_base64_attached :evidence
      belongs_to :profile, optional: true
      belongs_to :venue, optional: true
      belongs_to :title, optional: true
      belongs_to :velma, optional: true
      belongs_to :selfie, optional: true
    end
  end
end
