class Title < ApplicationRecord
  has_many :venues
  has_many :velmas
  has_many :scores
end
