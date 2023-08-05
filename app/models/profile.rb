class Profile < ApplicationRecord
  has_one_attached :photo
  # has_rich_text :bio
  include Stampable

  belongs_to :user, optional: true
  has_many :scores

  validates :initials, :username,
    presence: true

  validates :initials,
    length: { maximum: 3 }

  validates :username,
    length: { maximum: 10 }

  validates :username,
    uniqueness: true

  def identifier
    if username.present? && initials.present?
      return "#{username} (#{initials})"
    end
    return username if username.present?
    return initials if initials.present?
    "Unknown"
  end
end
