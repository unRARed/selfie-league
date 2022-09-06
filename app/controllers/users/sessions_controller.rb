# frozen_string_literal: true

class Users::SessionsController < Devise::SessionsController
  # before_action :configure_sign_in_params, only: [:create]

  # GET /resource/sign_in
  # def new
  #   super
  # end

  # POST /resource/sign_in
  def create
    super do
      respond_to do |format|
        format.turbo_stream {
          return redirect_to root_path, status: :see_other
        }
      end
    end
  end
  #   super do
  #     flash.keep

  #     respond_to do |format|
  #       format.turbo_stream {
  #         return redirect_to my_selfies_path,
  #           status: :see_other, format: :html
  #       }
  #     end
  #   end
  # end

  # DELETE /resource/sign_out
  def destroy
    super do
      # Turbo requires redirects be :see_other (303);
      # so override Devise default (302)
      respond_to do |format|
        format.turbo_stream {
          return redirect_to after_sign_out_path_for(resource_name),
            status: :see_other
        }
      end
    end
  end
  # def destroy
  #   super
  # end
  # def destroy
  #   super do
  #     respond_to do |format|
  #       format.turbo_stream {
  #         return redirect_to my_selfies_path, status: :see_other
  #       }
  #     end
  #   end
  # end

  # protected

  # If you have extra params to permit, append them to the sanitizer.
  # def configure_sign_in_params
  #   devise_parameter_sanitizer.permit(:sign_in, keys: [:attribute])
  # end
end
