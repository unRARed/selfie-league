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
      :status,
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

  # TODO: should be each game's highest score
  def index
    authorize Score
    @view_detail = ViewDetail.new(
      META.merge title: 'Highest Scores',
        heading: "Highest Scores",
        introduction: "The highest scores on all the Titles across all eligible Venues.",
        path_helper: :score_path
    )
    @pagy, @scores = pagy_countless(Score.champs, items: 9)

    respond_to do |format|
      format.turbo_stream
      format.html
    end
  end

  def submitted
    authorize Score
    @view_detail = ViewDetail.new(
      META.merge title: 'New Evidence',
        heading: "New Evidence",
        introduction: "Select any good evidence here for further curation.",
        path_helper: :preview_score_path
    )
    @pagy, @scores = pagy_countless(Score.submitted, items: 9)

    respond_to do |format|
      format.turbo_stream { render :index } # POST
      format.html { render :index }
    end
  end

  def claimable
    authorize Score
    @view_detail = ViewDetail.new(
      META.merge title: 'Claimable Scores',
        heading: "Claimable Scores",
        introduction: "Set a score on a qualified machine? Find it here and claim it!<br>Please only make a claim if you are confident the evidence is your own.",
        path_helper: :claim_score_path
    )
    @pagy, @scores = pagy_countless(Score.claimable, items: 9)

    respond_to do |format|
      format.turbo_stream { render :index } # POST
      format.html { render :index }
    end
  end

  def selected
    authorize Score
    @view_detail = ViewDetail.new(
      META.merge title: 'Process Evidence',
        heading: "Process Evidence",
        introduction: "Click to inspect evidence and update score details to reflect.",
        path_helper: :score_path
    )
    @pagy, @scores = pagy_countless(Score.selected, items: 9)

    respond_to do |format|
      format.turbo_stream { render :index } # POST
      format.html {
        if @scores.empty?
          return redirect_to submitted_scores_path,
            flash: {
              info: "No evidence selected for processing right now. " \
                "Please select some first."
            }
        end

        render :index
      }
    end
  end

  # More or less the public version of the admin->curated index
  # where users can vouch for or dispute scores
  def questionable
    authorize Score
    @view_detail = ViewDetail.new(
      META.merge title: 'Curate Scores',
        heading: "Curate Scores",
        introduction: "Vouch for or dispute curated scores.",
        path_helper: :question_score_path
    )
    @pagy, @scores = pagy_countless(Score.curated, items: 9)

    respond_to do |format|
      format.turbo_stream { render :index } # POST
      format.html {
        if @scores.empty?
          return redirect_to selected_scores_path,
            flash: {
              info: "No processed evidence to vouch/dispute for right now. " \
                "Please process some first."
            }
        end

        render :index
      }
    end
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
      # format.turbo_stream
      # format.html { redirect_to @score }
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
    end
  end

  def update
    @score.update! score_params
    @view_detail = ViewDetail.new(
      META.merge path_helper: :score_path
    )

    flash.now[:success] = "That score has been updated."

    respond_to do |format|
      format.turbo_stream {
        if params[:source_path].present?
          @view_detail.path_helper = params[:source_path].to_sym
        end
      }
      format.html { redirect_to @score }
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
