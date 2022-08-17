class SelfiesController < ApplicationController
  before_action :set_selfie, only: [:edit, :show, :destroy]

  rescue_from ActiveRecord::RecordInvalid do
    render :edit
  end

  # Singular GET actions
  def show; end
  def edit; end

  def mine
    authorize Selfie
    @view_detail = ViewDetail.new(
      META.merge title: 'My Selfies',
        heading: "My Selfies",
        path_helper: :selfie_path
    )
    @pagy, @selfies = pagy_countless(current_user.selfies, items: 9)

    respond_to do |format|
      format.html
      format.turbo_stream
    end
  end

  def new
    @selfie = Selfie.new
    authorize @selfie
  end

  def create
    @selfie = Selfie.new
    authorize @selfie
    @selfie.user = current_user
    @selfie.photo.attach data: selfie_photo_params[:photo]
    @selfie.save!

    respond_to do |format|
      # format.turbo_stream
      format.html {
        redirect_to my_selfies_path,
          flash: { success: 'Selfie submitted successfully!'}
      }
      format.json  { render :json => @selfie }
    end
  rescue ActiveRecord::RecordInvalid
    render :new
  end

  def destroy
    @selfie.destroy!

    flash.now[:success] = "Your selfie has been removed."

    respond_to do |format|
      format.turbo_stream
      format.html {
        redirect_back fallback_location: my_selfies_path
      }
      format.json  { render :json => @selfie }
    end
  end

private

  def selfie_photo_params
    params.require(:selfie).permit(:photo)
  end

  def set_selfie
    raise ActiveRecord::RecordNotFound unless (
      @selfie = Selfie.find(params[:id])
    )
    authorize @selfie
  end
end
