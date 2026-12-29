require "application_system_test_case"

class OnlineSystemTest < ApplicationSystemTestCase
  test "a user is online on both kinds of page, until the page is closed" do
    # The model tests cover the real 5 seconds with a fake clock, so don't wait for them here.
    stub_const(LiveConnection, :TIME_TO_RETURN, 0.5.seconds) do
      visit root_path
      assert_link "Log in"
      assert_equal 0, LiveConnection.count

      log_in_as users(:alice)
      wait_until { users(:alice).online? }

      visit real_time_example_path
      assert_text "Connected"
      # Only the Vue page's own connection is left once the first page's has expired.
      wait_until { LiveConnection.count == 1 }
      assert users(:alice).online?

      visit "about:blank"
      wait_until { !users(:alice).online? }

      go_back
      wait_until { users(:alice).online? }
    end
  end

  test "a page opens one WebSocket, even when loaded directly" do
    log_in_as users(:alice)
    earlier = connections
    visit root_path
    assert_selector "turbo-cable-stream-source[connected]", count: 2, visible: :all
    sleep 0.5 # Time for a second one to open.
    assert_equal 1, (connections - earlier).size
  end

  test "logging out makes the user offline immediately" do
    log_in_as users(:alice)
    wait_until { users(:alice).online? }

    click_on "Log out"
    assert_text "You have logged out."
    assert_not users(:alice).online?
  end

  private
    def connections = ActionCable.server.connections.dup
end
