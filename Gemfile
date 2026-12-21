source 'https://rubygems.org'

ruby "3.4.1"

gem 'rails', '~> 8.0'
gem 'rails-i18n'

# database and search index
gem 'opensearch-ruby', '~> 2.0'
gem 'opensearch-dsl'
gem 'opensearch-model', github: 'compliance-innovations/opensearch-rails', branch: 'main'
gem 'opensearch-rails', github: 'compliance-innovations/opensearch-rails', branch: 'main'
gem 'sqlite3'

# pagination
gem 'kaminari'
gem 'kaminari-i18n'

# authentication
gem 'omniauth'
gem 'omniauth-browserid'

# templates, css and other frontend related (bundling via esbuild + sass)
gem 'cssbundling-rails'
gem "jsbundling-rails", "~> 1.3"
gem 'slim-rails'

# misc
gem 'leaflet-rails'
gem 'validate_url'

gem 'puma'


group :development do
  gem 'awesome_print'
end

group :development, :test do
  gem 'capybara'
  gem 'launchy'
  gem 'pry'
  gem 'pry-rails'
  gem 'rspec-rails', '~> 7.0'
  gem 'rubocop'
  gem 'rubocop-rails'
end

group :test do
  gem 'database_cleaner-active_record'
  gem 'factory_bot_rails'
  gem 'faker'
  gem 'coveralls'
  gem 'rails-controller-testing'
  gem 'selenium-webdriver'
  gem 'shoulda-matchers', '~> 6.0'
  gem 'simplecov', require: false
end

gem "tzinfo-data", "~> 1.2024"
