class ScoreEngagementsController < ApplicationController
  include ActionView::RecordIdentifier
  before_action :load_score

  def create
    engagement = @score.engagements.build(engagement_params)
    authorize @engagement, policy_class: ScoreEngagementPolicy
    engagement.user = current_user
    engagement.save!

    @view_detail = ViewDetail.new(
      META.merge path_helper: engagement_path(engagement)
    )
    flash[:success] =
      "Your #{engagement.kind} was recorded for that Score."

    respond_to do |format|
      format.turbo_stream { render "scores/engage" }
      format.html { redirect_back fallback_location: score_path(@score) }
      format.json  { render :json => @score }
    end
  end

  def destroy
    engagement = @score.engagements.
      find_by(kind: engagement_params[:kind], user: current_user)
    raise ActiveRecord::RecordNotFound if engagement.blank?

    authorize engagement, policy_class: ScoreEngagementPolicy
    engagement.destroy!

    @view_detail = ViewDetail.new(
      META.merge path_helper: engagement_path(engagement)
    )

    flash[:success] =
      "Your #{engagement.kind} was removed for that Score."

    respond_to do |format|
      format.turbo_stream { render "scores/engage" }
      format.html {
        redirect_back fallback_location: selected_scores_path
      }
      format.json  { render :json => @score }
    end
  end

private

  def engagement_path(engagement)
    case engagement.kind
    when "claim"
      :claim_score_path
    else
      :question_score_path
    end
  end

  def load_score
    # NOTE: because you can only have 1 of any :kind,
    #       we don't need to target with the engagement
    #       id, only the parent score (engageable) id
    @score = Score.find(engagement_params[:engageable_id])
  end

  def engagement_params
    params.require(:engagement).permit(:kind, :engageable_id)
  end
end
