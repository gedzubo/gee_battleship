require "application_system_test_case"

class LobbySystemTest < ApplicationSystemTestCase
  test "the list of online users updates by itself" do
    # The model tests cover the real 5 seconds with a fake clock, so don't wait for them here.
    stub_const(LiveConnection, :TIME_TO_RETURN, 0.5.seconds) do
      log_in_as users(:alice)
      assert_selector "h1", text: "Lobby"
      assert_text "Nobody else is online"

      # An open dialog has to survive the update.
      click_on "How to play"

      using_session "bob" do
        log_in_as users(:bob)
        assert_selector "li", text: "Alice"
      end

      assert_selector "li", text: "Bob", visible: :all
      assert_selector "dialog", text: "Place your five ships on the grid."
      click_on "Close"

      using_session("bob") { visit "about:blank" }
      assert_text "Nobody else is online", wait: 5
    end
  end

  test "a change that arrives while the page is already refreshing isn't lost" do
    log_in_as users(:alice)
    assert_selector "turbo-cable-stream-source[connected]", visible: :all
    sleep 0.5 # Let the refresh on connecting finish.

    requests = evaluate_async_script(<<~JS)
      const done = arguments[0]
      let requests = 0
      // Slow the first request down, so that the refresh arrives before it has finished.
      document.addEventListener('turbo:before-fetch-request', (event) => {
        if (requests++ > 0) return
        event.preventDefault()
        setTimeout(() => event.detail.resume(), 500)
      })
      Turbo.visit(location.href, { action: 'replace' })
      Turbo.renderStreamMessage('<turbo-stream action="refresh"></turbo-stream>')
      setTimeout(() => done(requests), 1500)
    JS
    assert_equal 2, requests
  end
end
