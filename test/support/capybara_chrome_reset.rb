require "capybara/selenium/driver"

# Capybara 3.40 resets Chrome between tests by clearing data for the origin "*".
# Recent Chrome versions (seen in 159) reject that with "* is not a valid URL".
# Clear all cookies, and storage for the app's own address, instead.
# Remove this file once a Capybara release fixes it.
module CapybaraChromeReset
  private
    def execute_cdp(command, **params)
      return super unless command == "Storage.clearDataForOrigin" && params[:origin] == "*"

      super("Network.clearBrowserCookies")
      super(command, **params, origin: Capybara.current_session.server.base_url)
    end
end

Capybara::Selenium::Driver::ChromeDriver.prepend CapybaraChromeReset
