class Velma < ApplicationRecord
  belongs_to :user, optional: true
  belongs_to :title, optional: true
  belongs_to :venue, optional: true
  has_many :scores

  validates :mac, presence: true, uniqueness: true
end
