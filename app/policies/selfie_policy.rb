class SelfiePolicy < ApplicationPolicy
  def new?
    create?
  end

  def create?
    user?
  end

  def mine?
    user?
  end

  class Scope < Scope
    # NOTE: Be explicit about which records you allow access to!
    # def resolve
    #   scope.all
    # end
  end
end
