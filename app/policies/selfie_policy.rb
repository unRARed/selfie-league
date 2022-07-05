class SelfiePolicy < ApplicationPolicy
  def new?
    create?
  end

  def create?
    profile_complete?
  end

  def mine?
    profile_complete?
  end

  class Scope < Scope
    # NOTE: Be explicit about which records you allow access to!
    # def resolve
    #   scope.all
    # end
  end
end
