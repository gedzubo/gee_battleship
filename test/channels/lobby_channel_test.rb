require "test_helper"

class LobbyChannelTest < ActionCable::Channel::TestCase
  setup { stub_connection current_session: users(:alice).sessions.create! }

  test "follows the online users, and refreshes once in case the page missed a change" do
    subscribe signed_stream_name: Turbo::StreamsChannel.signed_stream_name("lobbies")

    assert_has_stream "lobbies"
    assert_equal 1, transmissions.size
    assert_includes transmissions.last, 'action="refresh"'
  end

  test "rejects a stream name that isn't signed" do
    subscribe signed_stream_name: "lobbies"

    assert subscription.rejected?
    assert_empty transmissions
  end
end
