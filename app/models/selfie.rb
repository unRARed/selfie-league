class Selfie < ApplicationRecord
  has_one_base64_attached :photo
  include ActiveStorable

  belongs_to :user
  has_one :score

  validates :photo, presence: true

  def photo_thumb(size)
    if (variant = fit('photo', width: size, height: size, crop: true))
      return variant
    end
    photo
  end
end
