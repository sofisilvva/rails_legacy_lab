ENV['RAILS_ENV'] ||= 'test'
require File.expand_path('../../config/environment', __FILE__)
require 'rails/test_help'
require 'sidekiq/testing'
require 'minitest/reporters'

Minitest::Reporters.use!

# Use fake mode by default — jobs are pushed to an in-memory array
Sidekiq::Testing.fake!

class ActiveSupport::TestCase
  # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
  fixtures :all

  # Clear Sidekiq jobs between tests
  setup do
    Sidekiq::Worker.clear_all
  end
end
