require "test_helper"

class HeartbeatChannelTest < ActionCable::Channel::TestCase
  setup do
    freeze_time
    @alice = users(:alice)
    stub_connection current_session: @alice.sessions.create!
  end

  test "subscribing makes the user online" do
    subscribe
    assert @alice.online?
  end

  test "replying keeps the user online" do
    subscribe
    travel 20.seconds
    perform :reply

    travel 20.seconds
    assert @alice.online?
  end

  test "unsubscribing makes the user offline after 5 seconds" do
    subscribe
    unsubscribe
    assert @alice.online?

    travel 5.seconds
    assert_not @alice.online?
  end
end
