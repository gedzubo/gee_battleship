require "test_helper"

class UserOnlineTest < ActiveSupport::TestCase
  include ActionCable::TestHelper

  setup do
    freeze_time
    @alice = users(:alice)
    @session = @alice.sessions.create!
  end

  test "a user without connections is offline" do
    assert_not @alice.online?
    assert_empty User.online
  end

  test "a user is online while a connection keeps replying" do
    connection = LiveConnection.open(@session)

    3.times do
      travel 24.seconds
      assert @alice.online?
      connection.keep_open
    end
    assert_equal [ @alice ], User.online.to_a
  end

  test "a connection stops counting after 25 seconds without a reply" do
    LiveConnection.open(@session)

    travel 25.seconds
    assert_not @alice.online?
    assert_empty User.online
  end

  test "a user goes offline 5 seconds after their last connection closes" do
    LiveConnection.open(@session).close

    travel 4.seconds
    assert @alice.online?
    travel 1.second
    assert_not @alice.online?
  end

  test "a user stays online when a page is refreshed" do
    LiveConnection.open(@session).close
    travel 1.second
    LiveConnection.open(@session)

    travel 10.seconds
    assert @alice.online?
  end

  test "a user with several connections is listed once, and stays online when one closes" do
    LiveConnection.open(@session)
    LiveConnection.open(@session).close

    assert_equal [ @alice ], User.online.to_a
    travel 10.seconds
    assert @alice.online?
  end

  test "logging out makes the user offline immediately" do
    LiveConnection.open(@session)

    assert_announced { @session.destroy }
    assert_not @alice.online?
  end

  test "logging out leaves a user online who is connected through another session" do
    LiveConnection.open(@session)
    LiveConnection.open(@alice.sessions.create!)

    assert_not_announced { @session.destroy }
    assert @alice.online?
  end

  test "a session that has ended can't be connected" do
    connection = LiveConnection.open(@session)
    Session.find(@session.id).destroy

    connection.keep_open
    LiveConnection.open(@session)
    assert_not @alice.online?
  end

  test "a connection counts again when replies resume, such as after sleep" do
    connection = LiveConnection.open(@session)
    travel 1.hour
    LiveConnection.delete_expired
    assert_not @alice.online?

    assert_announced { connection.keep_open }
    assert @alice.online?
  end

  test "only the first connection announces that the user is online" do
    assert_announced { LiveConnection.open(@session) }
    assert_not_announced { LiveConnection.open(@session) }
  end

  test "expired connections are deleted, and announced once the user is offline" do
    LiveConnection.open(@session)
    LiveConnection.open(@session).close

    travel 5.seconds
    assert_not_announced { LiveConnection.delete_expired }
    assert_equal 1, LiveConnection.count

    travel 20.seconds
    assert_announced { LiveConnection.delete_expired }
    assert_equal 0, LiveConnection.count
    assert_not_announced { LiveConnection.delete_expired }
  end

  private
    def assert_announced(&) = assert_broadcasts("online_users", 1, &)
    def assert_not_announced(&) = assert_no_broadcasts("online_users", &)
end
