class Score < ApplicationRecord
  has_one_base64_attached :evidence
end
