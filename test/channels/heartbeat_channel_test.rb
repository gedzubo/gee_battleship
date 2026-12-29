require "test_helper"

class HeartbeatChannelTest < ActionCable::Channel::TestCase
  setup do
    freeze_time
    @alice = users(:alice)
    @session = @alice.sessions.create!
    stub_connection current_session: @session
  end

  test "subscribing makes the user online" do
    subscribe session_id: @session.id.to_s
    assert @alice.online?
  end

  test "replying keeps the user online" do
    subscribe session_id: @session.id.to_s
    travel 20.seconds
    perform :reply

    travel 20.seconds
    assert @alice.online?
  end

  test "unsubscribing makes the user offline after 5 seconds" do
    subscribe session_id: @session.id.to_s
    unsubscribe
    assert @alice.online?

    travel 5.seconds
    assert_not @alice.online?
  end

  test "rejects a page from before someone else logged in" do
    subscribe session_id: (@session.id + 1).to_s
    assert subscription.rejected?
    assert_not @alice.online?
  end
end
