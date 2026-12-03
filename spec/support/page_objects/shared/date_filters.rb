# frozen_string_literal: true

module PageObjects
  # The `as: :date_time_range` filter of active_admin_datetimepicker. Takes
  # times or "YYYY-MM-DD HH:MM" strings. Its xdsoft overlay closes only on an
  # outside mousedown and then covers the Filter button under Cuprite, so this
  # filter hides it after typing.
  class DateTimeRangeFilter < ActiveAdminPageObjects::DateRangeFilter
    private

    def iso(value)
      value.respond_to?(:strftime) ? value.strftime('%Y-%m-%d %H:%M') : value.to_s
    end

    def fill_date(input, value)
      type_date(input, iso(value))
      return if Capybara.current_driver == :rack_test

      session = root_element.session
      session.execute_script("jQuery('.xdsoft_datetimepicker:visible').hide();")
      session.assert_no_selector('.xdsoft_datetimepicker', visible: :visible)
    end
  end
end

ActiveAdminPageObjects.register_filter_class('date_time_range', PageObjects::DateTimeRangeFilter)
