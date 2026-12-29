require "test_helper"
require_relative "support/capybara_chrome_reset"

# Let tests find buttons and fields by their aria-label.
Capybara.enable_aria_label = true

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  # Two at a time, because each test starts one or more copies of Chrome.
  parallelize(workers: 2, threshold: 5)

  driven_by :selenium, using: :headless_chrome, screen_size: [ 1400, 1400 ] do |options|
    # Lets tests read the browser console.
    options.logging_prefs = { browser: "ALL" }
    # Chrome's warning about leaked passwords covers the page after a login, and swallows clicks.
    options.add_preference("profile.password_manager_leak_detection", false)
  end

  private
    def log_in_as(user)
      visit new_session_path
      fill_in "Username", with: user.username
      fill_in "Password", with: "foggy-lighthouse-58"
      click_on "Log in"
      assert_button "Log out"
    end

    # For changes that the page doesn't show.
    def wait_until(seconds: 5)
      deadline = Time.current + seconds
      until yield
        flunk "Still waiting after #{seconds} seconds" if Time.current > deadline
        sleep 0.1
      end
    end
end
