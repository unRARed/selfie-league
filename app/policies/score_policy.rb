class ScorePolicy < ApplicationPolicy
  def show?
    true
  end

  def preview?
    user?
  end

  def question?
    user?
  end

  def claim?
    user?
  end

  def select?
    user?
  end

  def edit?
    user?
  end

  def update?
    user?
  end

  def submitted?
    user?
  end

  def claimable?
    user?
  end

  def questionable?
    user?
  end

  def selected?
    user?
  end

  def ignore?
    admin?
  end

  def curated?
    admin?
  end

  def published?
    admin?
  end

  def arrived?
    admin?
  end

  def ignored?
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
