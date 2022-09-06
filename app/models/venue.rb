class Venue < ApplicationRecord
  store :metadata,
    accessors: [
      :owner_name,
      :owner_email,
      :owner_phone
    ]
  before_validation :ensure_slug

  has_many :velmas
  has_many :scores
  has_many :residencies
  has_many :titles,
    through: :residencies,
    class_name: "Title"
  belongs_to :submitter,
    class_name: "User",
    optional: true

  validates :name, :postal_code, :owner_name, :owner_email, :owner_phone,
    presence: true

  validates :slug,
    presence: true,
    uniqueness: true

  validates_format_of :postal_code,
    with: /\d{5}-?.*/,
    message: "must be in format of 12345 or 12345-1234",
    allow_blank: true

  def to_param
    slug
  end

private

  def ensure_slug
    return if slug.present?
    self.slug = self.name&.parameterize
  end
end
