source "https://rubygems.org"
git_source(:github) { |repo| "https://github.com/#{repo}.git" }

ruby "3.1.2"

# Bundle edge Rails instead: gem "rails", github: "rails/rails", branch: "main"
gem "rails", "~> 7.0.3"

# The modern asset pipeline for Rails [https://github.com/rails/propshaft]
gem "propshaft"

# Use postgresql as the database for Active Record
gem "pg", "~> 1.1"

# Use the Puma web server [https://github.com/puma/puma]
gem "puma", "~> 5.0"

# Bundle and transpile JavaScript [https://github.com/rails/jsbundling-rails]
gem "jsbundling-rails"

# Hotwire's SPA-like page accelerator [https://turbo.hotwired.dev]
gem "turbo-rails"

# Hotwire's modest JavaScript framework [https://stimulus.hotwired.dev]
gem "stimulus-rails"

# Bundle and process CSS [https://github.com/rails/cssbundling-rails]
gem "cssbundling-rails"

# Build JSON APIs with ease [https://github.com/rails/jbuilder]
gem "jbuilder"

# Use Redis adapter to run Action Cable in production
gem "redis", "~> 4.0"

# SLIM templates instead of ERB
gem "slim-rails"

# Factory Bot for test data
gem "factory_bot_rails"

# Dependency for ActiveStorage in Amazon S3
gem "aws-sdk-s3", require: false

# Image uploads via API/JSON requests
gem "active_storage_base64"

# So we can validate image uploads better
gem 'active_storage_validations'

# Admin via /shadow-knows
# gem "rails_admin", "~> 3.0" - no propshaft support yet... =(

# User authentication
gem "devise",
  git: "https://github.com/heartcombo/devise.git", branch: "main"
# gem "devise", github: "ghiculescu/devise", branch: "error-code-422" # https://github.com/heartcombo/devise/pull/5340 not yet merged
# gem "responders", github: "heartcombo/responders" # https://github.com/heartcombo/responders/pull/223 not yet released
# gem "devise",
#   git: "https://github.com/ghiculescu/devise.git",
#   branch: "error-code-422"

gem "inline_svg"

# for fonts via cloudfront
gem 'rack-cors'

# better HTML emails
gem 'premailer-rails'

# pagination
gem 'kaminari'

# modern pagination
gem "pagy"

# authorization
gem "pundit"

#################
## Client Deps ##
#################

gem "listen"

# Use Kredis to get higher-level data types in Redis [https://github.com/rails/kredis]
# gem "kredis"

# Use Active Model has_secure_password [https://guides.rubyonrails.org/active_model_basics.html#securepassword]
# gem "bcrypt", "~> 3.1.7"

# Windows does not include zoneinfo files, so bundle the tzinfo-data gem
gem "tzinfo-data", platforms: %i[ mingw mswin x64_mingw jruby ]

# Reduces boot times through caching; required in config/boot.rb
gem "bootsnap", require: false

# Use Active Storage variants [https://guides.rubyonrails.org/active_storage_overview.html#transforming-images]
gem "image_processing", "~> 1.2"

group :development, :test do
  # See https://guides.rubyonrails.org/debugging_rails_applications.html#debugging-with-the-debug-gem
  gem "debug", platforms: %i[ mri mingw x64_mingw ]

  %w[rspec-core rspec-expectations rspec-mocks rspec-rails rspec-support].each do |lib|
    gem lib, git: "https://github.com/rspec/#{lib}.git", branch: 'main'
  end

  gem 'faker', :git => 'https://github.com/faker-ruby/faker.git', :branch => 'master'

  # byebug and binding.pry benefits
  gem 'pry-byebug'
end

group :test do
  gem 'simplecov', require: false
  gem "capybara"
  gem 'database_cleaner-active_record'
  # gem 'database_cleaner-redis'
  gem 'webdrivers', '~> 5.0', require: false
  gem 'rack_session_access'
  gem 'shoulda-matchers', '~> 5.0'
  gem 'pundit-matchers'
end

group :development, :native_dev do
  # Add speed badges [https://github.com/MiniProfiler/rack-mini-profiler]
  # gem "rack-mini-profiler"

  # Speed up commands on slow machines / big apps [https://github.com/rails/spring]
  # gem "spring"

  gem "letter_opener"
end

group :development do
  # Use console on exceptions pages [https://github.com/rails/web-console]
  gem "web-console"
end
