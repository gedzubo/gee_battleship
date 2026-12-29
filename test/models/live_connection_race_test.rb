require "test_helper"
require_relative "../support/after_query"

class LiveConnectionRaceTest < ActiveSupport::TestCase
  include ActionCable::TestHelper
  include AfterQuery

  # Inside a test's usual transaction, threads would share one database connection.
  self.use_transactional_tests = false

  teardown do
    LiveConnection.delete_all
    Session.delete_all
  end

  test "a reply that arrives just as the time runs out doesn't leave the user looking offline" do
    freeze_time
    alice = users(:alice)
    connection = LiveConnection.open(alice.sessions.create!)
    travel 24.seconds

    other_page = nil
    after_query(/SELECT 1 AS one FROM "live_connections"/) do
      travel 1.second
      other_page = Thread.new { LiveConnection.delete_expired }
      other_page.join(0.5) # Long enough to finish, unless it has to wait for the reply.
    end

    assert_no_broadcasts("lobbies") do
      connection.keep_open
      other_page.join
    end
    assert alice.online?
  end
end
