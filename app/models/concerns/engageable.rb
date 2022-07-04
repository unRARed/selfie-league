module Engageable
  extend ActiveSupport::Concern

  included do
    has_many :engagements,
      :as => :engageable,
      :dependent => :destroy
      # :inverse_of => name.downcase.to_sym

    Engagement::KINDS.each do |kind|
      has_many kind.to_s.pluralize.to_sym,
        -> { where(kind: kind.to_s) },
        :as => :engageable,
        :dependent => :destroy,
        # :inverse_of => name.downcase.to_sym,
        :class_name => 'Engagement'
    end
  end
end
