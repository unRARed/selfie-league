# config/initializers/config_for_reloader.rb
if ['development', 'native_dev'].include? Rails.env
  config_for_reloader =
    ActiveSupport::FileUpdateChecker.new(["config/ios.yml"]) do
      Rails.application.config.ios =
        Rails.application.config_for(:ios)
    end

  ActiveSupport::Reloader.to_prepare do
    config_for_reloader.execute_if_updated
  end
end
