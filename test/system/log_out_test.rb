require "application_system_test_case"

class LogOutSystemTest < ApplicationSystemTestCase
  test "logging out disconnects every tab of this browser, but not the user's other browser" do
    log_in_as users(:alice)
    visit real_time_example_path
    assert_text "Connected"

    using_session "other browser" do
      log_in_as users(:alice)
      visit real_time_example_path
      assert_text "Connected"
    end

    other_tab = open_new_window
    within_window other_tab do
      visit root_path
      click_on "Log out"
      assert_text "You have logged out."
    end

    assert_no_text "Connected"

    using_session "other browser" do
      within "section[aria-label='Own channel']" do
        fill_in "Message", with: "Still here"
        click_on "Send"
        assert_selector "li", text: "Still here"
      end
      assert_text "Connected"
    end

    # The first browser never got the message, and can't use the page any more.
    assert_no_text "Still here"
    within "section[aria-label='Live props']" do
      fill_in "Message", with: "Hello"
      click_on "Send"
    end
    assert_selector "h1", text: "Log in"
  end
end
