# Capybara 3.40 resets Chrome between tests with
#   Storage.clearDataForOrigin(origin: "*")
# Recent Chrome versions reject "*" as an origin ("* is not a valid URL"),
# which fails every system test during teardown. Fall back to clearing all
# cookies through the Network domain, which is what that call was doing.
# Remove this file once Capybara ships a fix.
require "capybara/selenium/driver"
require "capybara/selenium/driver_specializations/chrome_driver"

module CapybaraChromeResetPatch
  private

  def execute_cdp(cmd, params = {})
    super
  rescue Selenium::WebDriver::Error::InvalidArgumentError
    raise unless cmd == "Storage.clearDataForOrigin" && params[:origin] == "*"
    super("Network.clearBrowserCookies")
  end
end

Capybara::Selenium::Driver::ChromeDriver.prepend(CapybaraChromeResetPatch)
