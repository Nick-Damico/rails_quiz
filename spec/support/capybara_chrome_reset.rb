
# FIX: for Capybara issue #2865:
# Chrome 158+ rejects "*" as an origin.
module ClearStorageWithoutWildcardOrigin
  private

    def execute_cdp(cmd, params = {})
      return super unless cmd == "Storage.clearDataForOrigin" &&
                          params[:origin] == "*"

      types = params[:storageTypes].to_s.split(",")

      # Clear cookies across all origins.
      super("Network.clearBrowserCookies") if types.delete("cookies")

      # Clear remaining storage using the application's actual origin.
      origin = Capybara.current_session.server&.base_url

      if origin && types.any?
        super(
          cmd,
          params.merge(
            origin: origin,
            storageTypes: types.join(",")
          )
        )
      end
    end
end

require "capybara/selenium/driver"
require "capybara/selenium/driver_specializations/chrome_driver"

if Gem.loaded_specs["capybara"].version <= Gem::Version.new("3.40.0")
  Capybara::Selenium::Driver::ChromeDriver.prepend(
    ClearStorageWithoutWildcardOrigin
  )
end
