class Venue < ApplicationRecord
  before_validation :ensure_slug

  has_many :velmas

  has_many :scores
  # has_many :titles, through: :scores

  has_many :residencies
  has_many :titles,
    through: :residencies,
    class_name: "Title"

  validates :name, :slug,
    presence: true,
    uniqueness: true

  def to_param
    slug
  end

private

  def ensure_slug
    return if slug.present?
    self.slug = self.name.parameterize
  end
end
