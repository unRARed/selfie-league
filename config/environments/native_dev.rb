# frozen_string_literal: true

require Rails.root.join("config/environments/development")

Rails.application.configure do
  # for https tunnel
  Rails.application.config.hosts << "selfieleague.loca.lt"
  config.x.host = "selfieleague.loca.lt"
  config.hosts << config.x.host
  url_options = { host: config.x.host, protocol: config.x.protocol }
  Rails.application.routes.default_url_options[:host] = config.x.host
  config.action_mailer.default_url_options = url_options
  config.asset_host =
    ENV["ASSET_HOST"] || "#{config.x.protocol}#{config.x.host}"
  config.action_cable.allowed_request_origins = [
    "https://#{config.x.host}"
  ]
end
