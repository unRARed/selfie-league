class VenuesController < ApplicationController
  # legacy - consider removing / replacing
  def show
    raise ActiveRecord::RecordNotFound unless (
      venue = Venue.find_by(slug: params[:id])
    )
    authorize venue
    @view_detail = ViewDetail.new(
      META.merge title: venue.name,
        heading: venue.name,
        introduction: "The highest scores at #{venue.name}.",
        path_helper: :score_path
    )
    @pagy, @scores = pagy_countless(Score.at_venue(venue.slug), items: 9)

    helpers.is_display? ?
      render(template: "scores/index", layout: "wide") :
      render(template: "scores/index")
  end
end
