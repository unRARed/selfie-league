class Profile < ApplicationRecord
  has_one_attached :photo
  # has_rich_text :bio

  belongs_to :user, optional: true
  has_many :scores

  before_validation :upcase_identity

  validates :initials,
    :username,
    presence: true

  validates :username,
    uniqueness: true

private

  def upcase_identity
    self.initials = self.initials.upcase if self.initials
    self.username = self.username.upcase if self.username
  end
end
