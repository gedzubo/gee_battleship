ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"
require_relative "test_helpers/session_test_helper"

module ActiveSupport
  class TestCase
    # Run tests in parallel with specified workers
    parallelize(workers: :number_of_processors)

    # Build the frontend once, before the workers would all try to at the same time and block each other.
    parallelize_before_fork { ViteRuby.commands.build }

    # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
    fixtures :all

    # Login attempts are counted in the cache, so start each test from zero.
    setup { Rails.cache.clear }

    # Add more helper methods to be used by all tests here...
  end
end
