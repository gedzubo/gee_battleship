require "test_helper"

class ExampleChannelTest < ActionCable::Channel::TestCase
  test "sends a message to everyone" do
    subscribe
    assert_has_stream "example"

    assert_broadcast_on("example", text: "Hello") { perform :speak, text: "Hello" }
  end

  test "ignores an empty message" do
    subscribe

    assert_no_broadcasts("example") { perform :speak, text: " " }
  end
end
