class ProfilesController < ApplicationController
  before_action :set_profile

  rescue_from ActiveRecord::RecordInvalid do
    render :edit
  end

  def edit
  end

  def update
    @profile.assign_attributes profile_params
    @profile.save!

    redirect_to profile_path, flash: {
      success: "Your profile has been updated." }
  end

private

  def set_profile
    @profile = current_user.profile.present? ?
      current_user.profile :
      current_user.build_profile
    authorize @profile
  end

  def profile_params
    params.require(:profile).permit(
      :initials,
      :first_name,
      :last_name,
      :username,
      :zipcode,
      :photo,
      :bio,
    )
  end
end
