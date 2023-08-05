class ScoreEngagementPolicy < ApplicationPolicy
  def create?
    profile_complete?
  end

  def destroy?
    profile_complete?
  end

  class Scope < Scope
    # NOTE: Be explicit about which records you allow access to!
    # def resolve
    #   scope.all
    # end
  end
end
