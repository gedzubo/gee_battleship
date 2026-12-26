require "test_helper"
require_relative "support/capybara_chrome_reset"

# Let tests find buttons and fields by their aria-label.
Capybara.enable_aria_label = true

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  driven_by :selenium, using: :headless_chrome, screen_size: [ 1400, 1400 ] do |options|
    # Lets tests read the browser console.
    options.logging_prefs = { browser: "ALL" }
  end
end
