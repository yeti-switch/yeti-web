# frozen_string_literal: true

module Helpers
  module CdrFilters
    # Adds condition to the chips input of CDR reports.
    # @param with [String,nil] text value
    # @param option [String,nil] option of select value
    def add_cdr_filter(field, operator: nil, with: nil, option: nil)
      within('.cdr-filters') do
        click_button '+ Add filter'
        click_button field, exact: true
        find('.cdr-filters-operator').select(operator) if operator
        find('input.cdr-filters-value').set(with) if with
        find('select.cdr-filters-value').select(option) if option
        click_button 'Apply filter'
      end
    end
  end
end
