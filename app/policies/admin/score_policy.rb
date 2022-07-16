# frozen_string_literal: true

class Admin::ScorePolicy < ApplicationPolicy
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
