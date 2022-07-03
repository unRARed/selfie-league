class VenuesController < ApplicationController
  def show
    raise ActiveRecord::RecordNotFound unless (
      venue = Venue.find_by(slug: params[:id])
    )
    authorize venue
    @scores = Score.at_venue(venue.slug)

    @venue_name = venue.name
    helpers.is_display? ?
      render(template: "scores/index", layout: "wide") :
      render(template: "scores/index")
  end
end
