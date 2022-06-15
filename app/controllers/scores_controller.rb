class ScoresController < ApplicationController
  protect_from_forgery :with => :null_session,
    only: [:create]
  before_action :authenticate, only: [:create]
  before_action :set_score, only: [:edit, :update, :show]

  def index
    @scores = Score.published
  end

  def venue_index
    @scores = Score.at_venue(params[:venue_slug])
  end

  def create
    score = Score.new
    score.assign_attributes score_params
    # nested attributes assumes :id is the
    # key... but it ain't in this case
    if velma_mac = score.velma&.mac
      velma = Velma.find_or_create_by(mac: velma_mac)
      score.velma = velma
    end
    unless base64_image = evidence_param.dig(:evidence, :data)
      raise ActiveRecord::RecordInvalid
    end
    # convert the uploaded base64 data into valid Data URI
    score.evidence = { data: "data:image/jpeg;base64,#{base64_image}" }
    score.save!

    respond_to do |format|
      format.html
      format.json  { render :json => score }
    end
  end

  def edit
  end

  def update
    @score.update! score_params
    redirect_back fallback_location: scores_path
  end

  def evidence
    @scores = Score.with_attached_evidence.order(:id => :desc).limit(25)
  end

private

  def authenticate
    authenticate_or_request_with_http_basic do |_, password|
      password == ENV['SELFIE_LEAGUE_API_TOKEN']
    end
  end

  def set_score
    raise ActiveRecord::RecordNotFound unless (
      @score = Score.find(params[:id])
    )
  end

  def score_params
    params.require(:score).permit(
      :title_id,
      :venue_id,
      :value,
      velma_attributes: [:mac]
    )
  end

  def evidence_param
    params.require(:score).permit(evidence: [:data])
  end
end
