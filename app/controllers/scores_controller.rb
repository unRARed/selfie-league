class ScoresController < ApplicationController
  protect_from_forgery :with => :null_session,
    only: [:create]

  def index
    @scores = Score.published
  end

  def create
    score = Score.create(score_params)

    respond_to do |format|
      format.html
      format.json  { render :json => score }
    end
  end

  private

  def score_params
    params.require(:score).
      permit(:title, :venue, evidence: [:data])
  end
end
