class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_one :profile
  has_many :scores,
    :through => :profile

  def profile
    [] # TODO - gen profile with bio, avatar and initials
        # maybe also move the scores link here
  end
end
