class ScorePolicy < ApplicationPolicy
  def show?
    true
  end

  def preview?
    user?
  end

  def select?
    user?
  end

  def edit?
    user?
  end

  def update?
    edit?
  end

  def submitted?
    edit?
  end

  def selected?
    edit?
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

  def ignored?
    admin?
  end

  def destroy?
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
