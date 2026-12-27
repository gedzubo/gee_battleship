require "application_system_test_case"

class RealTimeExampleSystemTest < ApplicationSystemTestCase
  setup { ExampleMessages.clear }

  test "a message sent in one window appears in another" do
    log_in_as users(:alice)
    visit real_time_example_path
    assert_text "Connected"

    using_session "second window" do
      log_in_as users(:bob)
      visit real_time_example_path
      assert_text "Connected"

      send_message "Live props", "Saved by Rails"
      send_message "Own channel", "Straight through"
    end

    within("section[aria-label='Live props']") { assert_selector "li", text: "Saved by Rails", count: 1 }
    within("section[aria-label='Own channel']") { assert_selector "li", text: "Straight through", count: 1 }

    # Only the saved message is still there after a reload.
    refresh
    assert_text "Connected"
    assert_text "Saved by Rails"
    assert_no_text "Straight through"
  end

  private
    def send_message(section, text)
      within("section[aria-label='#{section}']") do
        fill_in "Message", with: text
        click_on "Send"
        assert_selector "li", text: text, count: 1
      end
    end
end
