source "https://rubygems.org"

ruby "3.4.5"

gem "rails", "~> 8.1.3"
gem "propshaft"
gem "pg", "~> 1.1"
gem "puma", ">= 5.0"
gem "importmap-rails"
gem "turbo-rails"
gem "stimulus-rails"
gem "tailwindcss-rails"
gem "jbuilder"

# Auth
gem "devise", "~> 5.0"

# SMS
gem "twilio-ruby", "~> 7.10"

# HTTP client for AI API
gem "faraday", "~> 2.0"
gem "faraday-retry"

# Background jobs & caching (Rails 8.1 builtins)
gem "solid_queue"
gem "solid_cache"
gem "solid_cable"
gem "mission_control-jobs"

# Utilities
gem "pagy"
gem "pundit"
gem "phonelib"
gem "kaminari"

gem "tzinfo-data", platforms: %i[windows jruby]

gem "bootsnap", require: false
gem "kamal", require: false
gem "thruster", require: false

group :development, :test do
  gem "debug", platforms: %i[mri windows], require: "debug/prelude"
  gem "bundler-audit", require: false
  gem "brakeman", require: false
  gem "rspec-rails"
  gem "factory_bot_rails"
  gem "faker"
  gem "dotenv-rails"
end

group :development do
  gem "web-console"
  gem "rubocop-rails-omakase", require: false
end

group :test do
  gem "webmock"
  gem "vcr"
  gem "shoulda-matchers"
end
