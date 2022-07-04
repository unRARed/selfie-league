class ScoreEngagementPolicy < ApplicationPolicy
  def create?
    user?
  end

  def destroy?
    user?
  end

  class Scope < Scope
    # NOTE: Be explicit about which records you allow access to!
    # def resolve
    #   scope.all
    # end
  end
end
