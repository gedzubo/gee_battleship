require "application_system_test_case"

class LogOutSystemTest < ApplicationSystemTestCase
  test "logging out covers this browser's other tabs, but not the user's other browser" do
    log_in_as users(:alice)

    vue_tab = open_new_window
    within_window vue_tab do
      visit real_time_example_path
      assert_text "Connected"
    end

    using_session "other browser" do
      log_in_as users(:alice)
    end
    wait_until { LiveConnection.count == 3 }

    within_window open_new_window do
      visit root_path
      click_on "Log out"
      assert_text "You have logged out."
      assert_no_selector "dialog"
    end

    within_window vue_tab do
      assert_selector "dialog", text: "You have logged out"
      assert_no_text "Connected"
    end

    # It can't be dismissed, because nothing on the page works any more.
    assert_selector "dialog", text: "You have logged out"
    2.times { find("dialog").send_keys :escape }
    assert_selector "dialog:modal", text: "You have logged out"
    within("dialog") { click_on "Log in" }
    assert_selector "h1", text: "Log in"

    using_session "other browser" do
      assert_no_selector "dialog"
      LiveConnection.open(users(:bob).sessions.create!)
      assert_selector "li", text: "Bob"
    end
  end

  test "logging out isn't interrupted by an update that arrives at the same time" do
    log_in_as users(:alice)
    wait_until { users(:alice).online? }
    sleep 0.5 # Let the refresh on connecting finish.
    # Slow enough for the update to arrive before the answer to logging out.
    page.driver.browser.network_conditions = { offline: false, latency: 500, throughput: 10_000_000 }

    # Turbo waits 150 ms before it acts on an update, so this one is still waiting when the form is sent.
    execute_script <<~JS
      Turbo.renderStreamMessage('<turbo-stream action="refresh"></turbo-stream>')
      setTimeout(() => document.querySelector('[data-log-out] button').click(), 50)
    JS
    assert_selector "h1", text: "Log in", wait: 5
    assert_text "You have logged out."
  ensure
    page.driver.browser.delete_network_conditions
  end

  test "the message stays when logging out also makes the user go offline" do
    log_in_as users(:alice)
    wait_until { users(:alice).online? }

    within_window open_new_window do
      visit root_path
      click_on "Log out"
      assert_text "You have logged out."
    end

    # Lobbies refresh when someone goes offline, which would replace this one with the welcome page.
    sleep 1
    assert_selector "dialog:modal", text: "You have logged out"
    assert_no_selector ".turbo-progress-bar"
  end

  test "the message stops a refresh that had already started" do
    log_in_as users(:alice)
    wait_until { users(:alice).online? }
    sleep 0.5 # Let the refresh on connecting finish.
    execute_script <<~JS
      document.addEventListener('turbo:before-fetch-request', (event) => {
        event.preventDefault()
        setTimeout(() => event.detail.resume(), 1500)
      }, { once: true })
      Turbo.visit(location.href, { action: 'replace' })
    JS

    users(:alice).sessions.destroy_all
    assert_selector "dialog:modal", text: "You have logged out"
    sleep 2
    assert_selector "dialog:modal", text: "You have logged out"
    assert_no_selector ".turbo-progress-bar"
  end

  test "the message stays on a match page that missed an update while it was hidden" do
    log_in_as users(:alice)
    match_tab = open_new_window
    within_window match_tab do
      visit match_path(Match.start(users(:alice), users(:bob)))
      assert_selector "[aria-label=Opponent] [aria-label=Offline]"
    end
    wait_until { LiveConnection.count == 2 }

    within_window open_new_window do
      visit root_path
      LiveConnection.open(users(:bob).sessions.create!)
      click_on "Log out"
      assert_text "You have logged out."
    end

    within_window match_tab do
      sleep 1 # Long enough to fetch the update that it missed.
      assert_selector "dialog:modal", text: "You have logged out"
    end
  end

  test "going back to a page from before logging out shows the message" do
    log_in_as users(:alice)
    visit real_time_example_path
    assert_text "Connected"
    click_on "Log out"
    assert_selector "h1", text: "Log in"

    go_back
    assert_selector "dialog:modal", text: "You have logged out"
  end
end
