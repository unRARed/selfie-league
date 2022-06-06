class Profile < ApplicationRecord
  has_one_attached :selfie
  has_rich_text :bio

  belongs_to :user, optional: true
  has_many :scores

  validates :initials,
    presence: true
end
