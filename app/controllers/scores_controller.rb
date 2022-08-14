class ScoresController < ApplicationController
  # So Velmas can post JSON from anywhere
  protect_from_forgery :with => :null_session,
    only: [:create]
  # use http basic auth to extract the API key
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

  rescue_from ActiveRecord::RecordInvalid, with: :render_edit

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

  def create_from_selfie
    raise ActiveRecord::RecordNotFound unless (
      @selfie = Selfie.find(score_params[:selfie_id])
    )
    authorize @selfie, :edit?

    @score = Score.new
    @score.assign_attributes score_params
    @score.profile = @selfie.user.profile
    @score.selfie = @selfie
    @score.evidence.attach @selfie.photo.blob
    if @score.is_title_long?
      @score.long_name = @selfie.user.profile.username.present? ?
        @selfie.user.profile.username :
        @selfie.user.profile.initials
    else
      @score.initials = @selfie.user.profile.initials
    end
    @score.transaction do
      @score.save!
      @selfie.update! is_submitted: true
    end

    flash.now[:success] =
      "Selfie submitted for publication consideration"

    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to @score }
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

private

  def authenticate
    authenticate_or_request_with_http_basic do |_, password|
      password == ENV['SELFIE_LEAGUE_API_TOKEN']
    end
  end

  def render_edit
    render @selfie.present? ? "selfies/edit" : :edit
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
      :selfie_id,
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
