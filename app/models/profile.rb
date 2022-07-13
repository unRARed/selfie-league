class Profile < ApplicationRecord
  has_one_attached :photo
  # has_rich_text :bio

  belongs_to :user, optional: true
  has_many :scores

  before_validation :upcase_initials

  validates :initials,
    :username,
    presence: true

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

private

  def upcase_initials
    return unless initials.present?
    self.initials = self.initials.upcase if self.initials
  end
end
