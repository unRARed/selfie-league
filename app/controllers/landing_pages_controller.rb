class LandingPagesController < PublicController
  # HOMEPAGE
  # NOTE: Cannot redirect from here as this is landing
  #       from the devise sign up / login
  def index; end

  def stamp
    redirect_to root_path, flash: {
      success: "Thanks for scanning our QR code! " \
        "Create an account today to start recording your best scores."
    }
  end

  def signed_in
    respond_to do |format|
      format.turbo_stream
    end
  end

  def how_it_works; end

  def suggest; end

  def not_found
    respond_to do |format|
      format.html { render status: 404 }
    end
  rescue ActionController::UnknownFormat
    render status: 404, text: "Not found"
  end

  def leaderboard
    unless params[:venue_id].present? || params[:title_id].present?
      return @scores = []
    end
    @scores = Score.published

    if params[:venue_id].present?
      @scores = @scores.where(venue_id: params[:venue_id])
    end
    if params[:title_id].present?
      @scores = @scores.where(title_id: params[:title_id])
    end
    @scores = @scores.order("value DESC")
  end

  def ui
    redirect_to root_path unless Rails.env.development?
  end
end
