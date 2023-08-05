class VenuesController < ApplicationController
  before_action :set_venue, except: [:new, :create, :titles]

  # legacy - consider removing / replacing
  def show
    @view_detail = ViewDetail.new(
      META.merge title: @venue.name,
        heading: @venue.name,
        introduction: "The highest scores at #{@venue.name}.",
        path_helper: :score_path
    )
    @pagy, @scores = pagy_countless(Score.at_venue(@venue.slug), items: 9)

    helpers.is_display? ?
      render(template: "scores/index", layout: "wide") :
      render(template: "scores/index")
  end

  def new
    @venue = Venue.new
    authorize(@venue)
  end

  def create
    @venue = Venue.new(venue_params)
    authorize(@venue)

    @venue.submitter = current_user

    @venue.save!

    redirect_to root_path,
      flash: { success: "Thanks for registering a new venue. " \
        "We'll be in touch soon!"
      }
  rescue ActiveRecord::RecordInvalid
    render :new
  end

  def edit; end
  def update; end

  def titles
    # TODO - limit per param
    venue = Venue.find(params[:venue_id])
    authorize venue

    @titles = venue.titles
    puts @titles.to_s
    @target = params[:target]

    respond_to do |format|
      format.turbo_stream
    end
  end

private

  def venue_params
    params.require(:venue).permit(
      :name,
      :owner_name,
      :owner_email,
      :owner_phone,
      :postal_code,
      :street_address,
      :city,
      :state,
      :phone,
      :website,
      :hours_of_operation
    )
  end

  def set_venue
    raise ActiveRecord::RecordNotFound unless (
      @venue = Venue.find_by(slug: params[:id])
    )
    authorize @venue
  end
end
