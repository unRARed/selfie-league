class ScoresController < ApplicationController
  # So Velmas can post JSON from anywhere
  protect_from_forgery :with => :null_session,
    only: [:create]

  before_action :authenticate, only: [:create]
  before_action :set_score,
    only: [
      :edit,
      :update,
      :show,
      :preview,
      :question,
      :claim,
      :verify_claims,
      :resolve_claim,
      :destroy
    ]

  after_action :verify_authorized, except: [:index, :submit]

  rescue_from ActiveRecord::RecordInvalid do
    render :edit
  end

  META = {
    title: "Selfie League",
    description: "All the best scores set on Selfie League-enhanced
      games. Backed by photo evidence carefully curated by the Selfie
      League community."
  }

  ########################
  # BEGIN Public actions #
  ########################

  # Singular GET actions
  def show; end
  def edit; end
  def claim; end

  def index
    @view_detail = ViewDetail.new(
      META.merge(
        title: "Global Leaderboard | Selfie League",
        heading: "Global Leaderboard",
        content: Score.leaderboard
      )
    )
    @scores = Score.leaderboard
    helpers.is_display? ?
      render(:index_display, :layout => "wide") :
      render(:index)
  end

  def submitted
    authorize Score
    @view_detail = ViewDetail.new(
      META.merge heading: "Recently Arrived Evidence",
        content: Score.submitted.page(params[:page])
    )
    @scores = Score.submitted.page(params[:page])
  end

  def claimable
    authorize Score
    @view_detail = ViewDetail.new(
      META.merge heading: "Evidence up for Grabs",
        content: Score.claimable.page(params[:page])
    )
    @scores = Score.claimable.page(params[:page])
  end

  # Admin: index of all currently pending claims
  def claims
    authorize Score
    @view_detail = ViewDetail.new(
      META.merge heading: "Pending Claims",
        content: Score.pending_claims.page(params[:page])
    )
    @scores = Score.pending_claims.page(params[:page])
  end

  # More or less the public version of the admin->curated index
  # where users can vouch for or dispute scores
  def questionable
    authorize Score
    @view_detail = ViewDetail.new(
      META.merge heading: "Curate Scores",
        content: Score.curated.page(params[:page])
    )
    @scores = Score.curated.page(params[:page])
  end

  def selected
    authorize Score
    @view_detail = ViewDetail.new(
      META.merge heading: "Inspect Selected Evidence",
        content: Score.selected.page(params[:page])
    )
    @scores = Score.selected.page(params[:page])
    render :evidence
  end

  def submit
    @score = Score.new
    @score.assign_attributes score_params
    # nested attributes assumes :id is the
    # key... but it ain't in this case
    if velma_mac = @score.velma&.mac
      velma = Velma.find_or_create_by(mac: velma_mac)
      @score.velma = velma
    end
    unless base64_image = evidence_param.dig(:evidence, :data)
      raise ActiveRecord::RecordInvalid
    end
    # convert the uploaded base64 data into valid Data URI
    @score.evidence = { data: "data:image/jpeg;base64,#{base64_image}" }
    @score.save!

    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to @score }
      format.json  { render :json => @score }
    end
  end

  def resolve_claim
    @score = Score.find(params[:id])
    authorize @score
    claim = @score.claims.find(params[:claim_id].to_i)
    user = claim.user

    # TODO: consider notifying failed claims via email notification
    # other_claims = @score.claims - [claim]

    @score.transaction do
      @score.update! profile: claim.user.profile
      @score.claims.each{|c| c.destroy! }
    end

    flash[:success] =
      "Claim from #{user.profile.identifier} has been accepted."

    respond_to do |format|
      # format.turbo_stream
      format.html {
        redirect_to claim_scores_path(page: params[:page])
      }
      format.json  { render :json => @score }
    end
  end

  def select
    @score = Score.find(params[:id])
    authorize @score
    unless @score.is_submitted?
      raise ArgumentError, 'Not a selectable score.'
    end
    @score.update is_selected: true
    flash.now[:success] =
      "That score has been moved into the curation process."

    respond_to do |format|
      format.turbo_stream
      format.html {
        redirect_to submitted_scores_path(page: params[:page])
      }
      format.json  { render :json => @score }
    end
  end

  def ignore
    @score = Score.find(params[:id])
    authorize @score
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

  def update
    @score.update! score_params
    flash.now[:success] = @score.is_curated? ?
      "That score is now being considered for publication." :
      "That score has been updated."

    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to @score }
      format.json  { render :json => @score }
    end
  end
  ######################
  # END Public actions #
  ######################

  # Singular Admin GET actions
  def verify_claims; end # single score / one or many claims

  def arrived
    authorize Score
    @view_detail = ViewDetail.new(
      META.merge heading: "Admin: Arrived Scores",
        content: Score.arrived.page(params[:page])
    )
    @scores = Score.arrived.page(params[:page])
  end

  def ignored
    authorize Score
    @view_detail = ViewDetail.new(
      META.merge heading: "Admin: Ignored Scores",
        content: Score.ignored.page(params[:page])
    )
    @scores = Score.ignored.page(params[:page])
    render :arrived
  end

  def curated
    authorize Score
    @view_detail = ViewDetail.new(
      META.merge heading: "Admin: Curated Scores",
        content: Score.curated.page(params[:page])
    )
    @scores = Score.curated.page(params[:page])
    render :evidence
  end

  def published
    authorize Score
    @view_detail = ViewDetail.new(
      META.merge heading: "Admin: Published Scores",
        content: Score.published.page(params[:page])
    )
    @scores = Score.published.page(params[:page])
    render :evidence
  end

  def destroy
    @score.destroy!

    flash.now[:success] = "That score has been removed."

    respond_to do |format|
      format.turbo_stream
      format.html { redirect_back fallback_location: curated_scores_path }
      format.json  { render :json => @score }
    end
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
    authorize @score
  end

  def score_params
    params.require(:score).permit(
      :title_id,
      :venue_id,
      :value,
      :initials,
      :long_name,
      :is_approved,
      velma_attributes: [:mac]
    )
  end

  def evidence_param
    params.require(:score).permit(evidence: [:data])
  end
end
