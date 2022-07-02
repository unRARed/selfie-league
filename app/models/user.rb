class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable, :confirmable,
         :recoverable, :rememberable, :validatable

  has_one :profile
  has_many :scores,
    :through => :profile
  has_many :velmas

  has_many :selfies,
    -> { order("created_at DESC") },
    dependent: :destroy
end
