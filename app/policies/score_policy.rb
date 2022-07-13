class ScorePolicy < ApplicationPolicy
  def show?
    true
  end

  def preview?
    profile_complete?
  end

  def question?
    profile_complete?
  end

  def claim?
    profile_complete?
  end

  def select?
    profile_complete?
  end

  def edit?
    profile_complete?
  end

  def update?
    profile_complete?
  end

  def submitted?
    profile_complete?
  end

  def claimable?
    profile_complete?
  end

  def questionable?
    profile_complete?
  end

  def selected?
    profile_complete?
  end

  def claims?
    admin?
  end

  def verify_claims?
    admin?
  end

  def resolve_claim?
    admin?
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
