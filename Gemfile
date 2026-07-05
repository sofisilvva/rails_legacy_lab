source 'https://rubygems.org'

gem 'rails', '5.0.7.2'
gem 'sqlite3', '~> 1.3.13'
gem 'sidekiq', '4.2.10'
gem 'redis', '~> 3.3.5'
gem 'sinatra', '~> 2.0', require: nil

# Pin transitive dependencies to versions compatible with Rails 4.2 / Ruby 2.3.
# Without these pins, Bundler resolves to latest versions that break on old Nokogiri.
gem 'nokogiri', '>= 1.10.0'
gem 'loofah'
gem 'rails-html-sanitizer'
gem 'rake', '~> 12.0'
gem 'ffi', '~> 1.15.5'

# Use SCSS for stylesheets
gem 'sass-rails', '~> 5.0'
# Use Uglifier as compressor for JavaScript assets
gem 'uglifier', '>= 1.3.0'
# Use jquery as the JavaScript library
gem 'jquery-rails'

group :development, :test do
  gem 'byebug', '~> 11.1'
end

group :test do
  gem 'minitest-reporters', '~> 1.1'
end
