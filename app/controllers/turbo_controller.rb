class TurboController < ApplicationController
  skip_after_action :verify_authorized

  def ios
    render json: Rails.application.config_for(:ios)
  end
end
