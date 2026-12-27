require "test_helper"

class ApplicationCable::ChannelTest < ActionCable::Channel::TestCase
  class UsernameChannel < ApplicationCable::Channel
    def subscribed
      transmit({ username: current_user.username })
    end
  end

  tests UsernameChannel

  test "channels can read the current user" do
    stub_connection current_session: users(:alice).sessions.create!

    subscribe
    assert_equal({ "username" => "Alice" }, transmissions.last)
  end
end
