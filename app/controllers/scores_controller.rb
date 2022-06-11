class ScoresController < ApplicationController
  protect_from_forgery :with => :null_session,
    only: [:create]
  before_action :authenticate, only: [:create]

  def index
    @scores = Score.published.with_attached_evidence
  end

  def evidence
    @scores = Score.with_attached_evidence.order(:id => :desc).limit(25)
  end

  def create
    score = Score.new
    score.assign_attributes score_params
    unless base64_image = evidence_param.dig(:evidence, :data)
      raise ActiveRecord::RecordInvalid
    end
    # fix the image
    score.evidence = { data: "data:image/jpeg;base64,#{base64_image}" }
    score.save!

    respond_to do |format|
      format.html
      format.json  { render :json => score }
    end
  end

  private

  def authenticate
    authenticate_or_request_with_http_basic do |_, password|
      password == ENV['SELFIE_LEAGUE_API_TOKEN']
    end
  end

  def score_params
    params.require(:score).permit(:title, :venue)
  end

  def evidence_param
    params.require(:score).permit(evidence: [:data])
  end
end
