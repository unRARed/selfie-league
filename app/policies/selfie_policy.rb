class SelfiePolicy < ApplicationPolicy
  def show?
    profile_complete? && record.user == user
  end

  def edit?
    profile_complete? &&
      record.user == user &&
      !record.is_submitted
  end

  def destroy?
    profile_complete? && record.user == user
  end

  def new?
    profile_complete?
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
