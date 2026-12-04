# frozen_string_literal: true

module PageObjects
  # app/assets/javascripts/tom-select.js turns selects with a tom-select class
  # into Tom Select widgets and hides the native select, so page object selects
  # go through the widget. Other selects and rack_test use the native select.
  module TomSelectControl
    WRAPPER_XPATH = './following-sibling::div[contains(concat(" ", @class, " "), " ts-wrapper ")][1]'

    private

    def native_select_visibility
      :all
    end

    # +search+ is the text typed into the search box of an ajax select.
    def choose_option(scope, label, search: nil)
      widget = tom_select(scope)
      return super unless widget

      if search
        widget.search_and_select(search, select: label)
      else
        widget.select(label)
      end
    end

    def chosen_item?(scope, label)
      widget = tom_select(scope)
      return super unless widget

      widget.control.has_item?(exact_text: label)
    end

    def no_chosen_item?(scope, label)
      widget = tom_select(scope)
      return super unless widget

      widget.control.has_no_item?(exact_text: label)
    end

    def tom_select(scope)
      return nil if Capybara.current_driver == :rack_test

      wrapper = native_select(scope).first(:xpath, WRAPPER_XPATH, minimum: 0, wait: false)
      wrapper && Section::TomSelect.new(scope, wrapper)
    end
  end
end

ActiveAdminPageObjects::SelectControl.prepend(PageObjects::TomSelectControl)
