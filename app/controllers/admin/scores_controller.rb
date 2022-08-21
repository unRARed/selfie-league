class Admin::ScoresController < AdminController
  before_action :set_score,
    only: [
      :verify_claims,
      :resolve_claim,
      :destroy,
      :ignore,
    ]

  # Singular Admin GET actions

  def verify_claims; end # single score / one or many claims

  ########################
  ## collection actions ##
  ########################

  def arrived
    authorize [:admin, Score]
    @view_detail = ViewDetail.new(
      META.merge title: 'Arrived Scores',
        heading: "Arrived Scores",
        path_helper: :score_path,
        is_admin: true
    )
    @pagy, @scores = pagy_countless(Score.submitted, items: 9)

    respond_to do |format|
      format.turbo_stream { render "scores/index" }
      format.html { render "scores/index" }
    end
  end

  def ignored
    authorize [:admin, Score]
    @view_detail = ViewDetail.new(
      META.merge title: 'Ignored Scores',
        heading: "Ignored Scores",
        path_helper: :score_path,
        is_admin: true
    )
    @pagy, @scores = pagy_countless(Score.ignored, items: 9)

    respond_to do |format|
      format.turbo_stream { render "scores/index" }
      format.html { render "scores/index" }
    end
  end

  def curated
    authorize [:admin, Score]
    @view_detail = ViewDetail.new(
      META.merge title: 'Publish Scores',
        heading: "Publish Scores",
        introduction: "Adjust and approve curated scores for publishing.",
        path_helper: :status_score_path,
        is_admin: true
    )
    @pagy, @scores = pagy_countless(Score.curated, items: 9)

    respond_to do |format|
      format.turbo_stream { render "scores/index" }
      format.html {
        if @scores.empty?
          return redirect_to root_path,
            flash: {
              info: "No scores awaiting publishing right now. " \
                "Check back later."
            }
        end

        render "scores/index"
      }
    end
  end

  def published
    authorize [:admin, Score]
    @view_detail = ViewDetail.new(
      META.merge title: 'Published Scores',
        heading: "Published Scores",
        path_helper: :score_path,
        is_admin: true
    )
    @pagy, @scores = pagy_countless(Score.published, items: 9)

    respond_to do |format|
      format.turbo_stream { render "scores/index" }
      format.html { render "scores/index" }
    end
  end

  # Admin: index of all currently pending claims
  def claims
    authorize [:admin, Score]
    @view_detail = ViewDetail.new(
      META.merge title: 'Acknowledge Claims',
        heading: "Acknowledge Claims",
        path_helper: :verify_claims_admin_score_path,
        is_admin: true
    )
    @pagy, @scores = pagy_countless(Score.pending_claims, items: 9)

    respond_to do |format|
      format.turbo_stream { render "scores/index" }
      format.html {
        if @scores.empty?
          return redirect_to root_path,
            flash: {
              info: "No pending claims to acknowledge right now. " \
                "Check back later."
            }
        end

        render "scores/index"
      }
    end
  end

  #####################
  ## mutable actions ##
  #####################

  def resolve_claim
    claim = @score.claims.find(params[:claim_id].to_i)
    claimee = claim.user

    # TODO: consider notifying failed claims via email notification
    if params[:deny]
      result = "denied"
    else
      result = "accepted"
      @score.update! profile: claimee.profile
    end
    @score.claims.destroy_all

    flash.now[:success] =
      "Claim from #{claimee.profile.identifier} has been #{result}."

    respond_to do |format|
      format.turbo_stream { render "admin/scores/destroy" }
      format.html {
        redirect_to claim_admin_scores_path(page: params[:page])
      }
    end
  end

  # Marks the score as "is_ignorable" - meaning this
  #   score is a template for comparing other scores
  #   to per the IgnoreScoresJob
  def ignore
    unless @score.is_submitted?
      raise ArgumentError, 'Cannot ignore that score.'
    end
    @score.update is_ignorable: true

    flash.now[:info] =
      "Score ignored. We'll try to ignore similar ones when submitted."

    respond_to do |format|
      format.turbo_stream
      format.html {
        redirect_to submitted_scores_path(page: params[:page])
      }
    end
  end

  def destroy
    @score.destroy!

    flash.now[:success] = "That score has been removed."

    respond_to do |format|
      format.turbo_stream
      format.html {
        redirect_back fallback_location: curated_admin_scores_path
      }
    end
  end

private

  def set_score
    raise ActiveRecord::RecordNotFound unless (
      @score = Score.find(params[:id])
    )
    authorize [:admin, @score]
  end
end
