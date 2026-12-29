require "test_helper"

class InertiaChannelTest < ActionCable::Channel::TestCase
  setup { stub_connection current_session: users(:alice).sessions.create! }

  test "refreshes once on connecting, in case the page missed a change" do
    subscribe stream: InertiaRails::LiveStream.signed("inertia:example")

    assert_has_stream "inertia:example"
    assert_equal [ { "__inertia" => { "event" => "refresh" } } ], transmissions
  end

  test "rejects a stream that isn't signed" do
    subscribe stream: "inertia:example"

    assert subscription.rejected?
    assert_empty transmissions
  end
end
