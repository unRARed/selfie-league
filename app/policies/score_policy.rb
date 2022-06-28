class ScorePolicy < ApplicationPolicy
  def show?
    true
  end

  def edit?
    user?
  end

  def select?
    user?
  end

  def update?
    user?
  end

  def submitted?
    user?
  end

  def selected?
    user?
  end

  def curated?
    admin?
  end

  def published?
    admin?
  end

  def destroy?
    admin?
  end

  class Scope < Scope
    # NOTE: Be explicit about which records you allow access to!
    # def resolve
    #   scope.all
    # end
  end
end
