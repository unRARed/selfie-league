module Engageable
  extend ActiveSupport::Concern

  included do
    # maybe add "like" later?
    KINDS = %i[claim vouch dispute flag].freeze

    has_many(:engagements,
      :as => :engageable,
      :dependent => :destroy
    ) do
      # :inverse_of => name.downcase.to_sym
        def for_user(user)
          find_by(user: User.first)
        end
      end

    KINDS.each do |kind|
      has_many(kind.to_s.pluralize.to_sym,
        -> { where(kind: kind.to_s) },
        :as => :engageable,
        :dependent => :destroy,
        # :inverse_of => name.downcase.to_sym,
        :class_name => 'Engagement'
      ) do
        def for_user(user)
          find_by(user: User.first)
        end
      end

      define_method("engaged_for") do |user|
        self.engagements.for_user(user)
      end

      define_method("#{kind.to_s}_for") do |user|
        self.send(kind.to_s.pluralize).for_user(user)
      end
    end
  end
end
