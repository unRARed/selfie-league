class SelfiesController < ApplicationController
  def mine
    @selfies = current_user.selfies.page(params[:page])
    authorize Selfie
  end

  def new
    @selfie = Selfie.new
    authorize @selfie
  end

  def create
    @selfie = Selfie.new
    authorize @selfie
    @selfie.user = current_user
    @selfie.save!
    @selfie.photo.attach data: params.dig(:selfie, :photo)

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

private

  def selfie_photo_params
    params.require(:selfie).permit(photo: :data)
  end
end
