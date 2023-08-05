# frozen_string_literal: true

class ApplicationPolicy
  attr_reader :user, :record

  def initialize(user, record)
    @user = user
    @record = record
  end

  def index?
    false
  end

  def show?
    false
  end

  def create?
    false
  end

  def new?
    create?
  end

  def update?
    false
  end

  def edit?
    update?
  end

  def destroy?
    false
  end

  def super_admin?
    Rails.env.develoment? ||
      user&.email == 'ryananthonyrichardson@gmail.com'
  end

  class Scope
    def initialize(user, scope)
      @user = user
      @scope = scope
    end

    def resolve
      raise NotImplementedError,
        "You must define #resolve in #{self.class}"
    end

    private

    attr_reader :user, :scope
  end

private

  def user?
    user.present?
  end

  def profile_complete?
    user? && user.profile.present?
  end

  def admin?
    profile_complete? && user.is_admin?
  end
end
