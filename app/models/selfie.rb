class Selfie < ApplicationRecord
  has_one_base64_attached :photo
  include ActiveStorable

  belongs_to :user
  has_one :score
end
