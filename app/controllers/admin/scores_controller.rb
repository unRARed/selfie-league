class Admin::ScoresController < AdminController
  before_action :set_score,
    only: [
      :verify_claims,
      :resolve_claim,
      :destroy,
      :ignore,
    ]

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

    flash[:success] =
      "Claim from #{claimee.profile.identifier} has been #{result}."

    respond_to do |format|
      # format.turbo_stream
      format.html {
        redirect_to claim_admin_scores_path(page: params[:page])
      }
      format.json  { render :json => @score }
    end
  end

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
      format.json  { render :json => @score }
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
      format.json  { render :json => @score }
    end
  end

  # Singular Admin GET actions
  def verify_claims; end # single score / one or many claims

  def arrived
    authorize [:admin, Score]
    @view_detail = ViewDetail.new(
      META.merge heading: "Admin: Arrived Scores",
        content: Score.arrived.page(params[:page])
    )
    @scores = Score.arrived.page(params[:page])
  end

  def ignored
    authorize [:admin, Score]
    @view_detail = ViewDetail.new(
      META.merge heading: "Admin: Ignored Scores",
        content: Score.ignored.page(params[:page])
    )
    @scores = Score.ignored.page(params[:page])
    render :arrived
  end

  def curated
    authorize [:admin, Score]
    @view_detail = ViewDetail.new(
      META.merge heading: "Admin: Curated Scores",
        content: Score.curated.page(params[:page])
    )
    @scores = Score.curated.page(params[:page])
    render "scores/evidence"
  end

  def published
    authorize [:admin, Score]
    @view_detail = ViewDetail.new(
      META.merge heading: "Admin: Published Scores",
        content: Score.published.page(params[:page])
    )
    @scores = Score.published.page(params[:page])
    render "scores/evidence"
  end

  # Admin: index of all currently pending claims
  def claims
    authorize [:admin, Score]
    @view_detail = ViewDetail.new(
      META.merge heading: "Pending Claims",
        content: Score.pending_claims.page(params[:page])
    )
    @scores = Score.pending_claims.page(params[:page])
  end

private

  def set_score
    raise ActiveRecord::RecordNotFound unless (
      @score = Score.find(params[:id])
    )
    authorize [:admin, @score]
  end
end
