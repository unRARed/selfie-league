class Title < ApplicationRecord
  has_many :venues
  has_many :velmas
  has_many :scores
  has_many :residencies

  scope :at_venue, -> (venue) {
    joins(:residencies).
      where("residencies.venue_id = ?", venue.id)
  }
end
