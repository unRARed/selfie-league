require_relative "boot"

require "rails"
# Pick the frameworks you want:
require "active_model/railtie"
require "active_job/railtie"
require "active_record/railtie"
require "active_storage/engine"
require "action_controller/railtie"
require "action_mailer/railtie"
require "action_mailbox/engine"
require "action_text/engine"
require "action_view/railtie"
require "action_cable/engine"
# require "rails/test_unit/railtie"

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

module CurrentHighScore
  class Application < Rails::Application
    # Initialize configuration defaults for originally generated Rails version.
    config.load_defaults 7.0

    # config.public_file_server.headers = {
    #   'Cache-Control' => 'public, max-age=31536000'
    # }

    config.active_record.yaml_column_permitted_classes =
      [ActiveSupport::HashWithIndifferentAccess]

    config.force_ssl = true

    config.exceptions_app = self.routes

    # Configuration for the application, engines, and railties goes here.
    #
    # These settings can be overridden in specific environments using the files
    # in config/environments, which are processed later.
    #
    config.time_zone = "Pacific Time (US & Canada)"
    # config.eager_load_paths << Rails.root.join("extras")

    config.active_storage.variant_processor = :mini_magick

    # Don't generate system test files.
    config.generators.system_tests = nil

    config.active_storage.resolve_model_to_route = :rails_storage_proxy

    config.active_job.queue_adapter = :sidekiq

    # GZip all responses
    config.middleware.use Rack::Deflater

    # Per "direct :cdn_image" in config/routes.rb
    config.asset_host =
      ENV["ASSET_HOST"] || "#{config.x.protocol}#{config.x.host}"

    config.middleware.insert_before 0, Rack::Cors do
      allow do
        origins ["https://selfieleague.com"]
        resource '/assets/*',
          headers: :any, methods: [:get, :post, :options]
      end
    end

    config.generators do |g|
      g.test_framework :rspec,
        feature_specs:    true,
        model_specs:      true,
        request_specs:    true,
        helper_specs:     true,
        controller_specs: false,
        fixtures:         false,
        view_specs:       false,
        routing_specs:    false
    end

    config.ios = config_for(:ios)
    # for the auto-reloading hack
    config.eager_load_paths << Rails.root.join("config/ios.yml")
  end
end
