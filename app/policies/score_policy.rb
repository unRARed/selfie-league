# frozen_string_literal: true

class ScorePolicy < ApplicationPolicy
  def index?
    true
  end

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

  def status?
    profile_complete?
  end

  def update?
    profile_complete? && (
      !record&.is_published? || user&.is_admin?
    )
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

  def create_from_selfie?
    profile_complete?
  end

  def selected?
    profile_complete?
  end

  class Scope < Scope
    # NOTE: Be explicit about which records you allow access to!
    # def resolve
    #   scope.all
    # end
  end
end
