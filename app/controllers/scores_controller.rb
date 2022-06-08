class ScoresController < ApplicationController
  protect_from_forgery :with => :null_session,
    only: [:create]

  def index
    @scores = Score.published
  end

  def create
    raise NotAuthorized unless auth_token
    score = Score.create(score_params)

    respond_to do |format|
      format.html
      format.json  { render :json => score }
    end
  end

  private

  def auth_token
    pattern = /^Bearer /
    auth_header = request.authorization
    token = auth_header.gsub(pattern, '') if auth_header&.match(pattern)
    return token if token == ENV['SELFIE_LEAGUE_API_TOKEN']
    nil
  end

  def score_params
    params.require(:score).
      permit(:title, :venue, evidence: [:data])
  end
end
