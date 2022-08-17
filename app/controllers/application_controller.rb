class ApplicationController < ActionController::Base
  helper Turbo::FramesHelper if Rails.env.test?
  helper Turbo::StreamsHelper if Rails.env.test?
  include Pagy::Backend

  # for ActiveStorage->variant handling
  include ActiveStorage::SetCurrent
  include ApplicationHelper
  include Pundit::Authorization
  after_action :verify_authorized, unless: :devise_controller?

  helper_method :is_display?

  NotAuthorized = Class.new(StandardError)

  rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized

  META = {
    title: "Selfie League",
    description: "All the best scores set on Selfie League-enhanced
      games. Backed by photo evidence carefully curated by the Selfie
      League community."
  }

  def is_display?
    params.has_key?(:display)
  end

private

  def user_not_authorized
    if current_user.present? && !current_user.profile.present?
      flash[:notice] = "Thanks for registering! " \
        "Complete your profile to begin claiming your scores."
      return redirect_to profile_path
    end
    flash[:alert] = "You are not authorized to perform this action."
    redirect_back(fallback_location: root_path)
  end

  rescue_from ActiveRecord::RecordNotFound do |exception|
    render_error_page(status: 404, text: 'Not found')
  end

  rescue_from ApplicationController::NotAuthorized do |exception|
    render_error_page(status: 403, text: 'Forbidden')
  end

  def render_flash
    render turbo_stream: turbo_stream.
      update(:flash, partial: "layouts/flash")
  end

  def render_error_page(status:, text:, template: 'errors/routing')
    respond_to do |format|
      format.turbo_stream
      format.html { render "shared/404", status: status }
      format.json { render json: {errors: [message: "#{status} #{text}"]}, status: status }
      # format.html { render template: template, status: status, layout: false }
      format.any  { head status }
    end
  end
end
