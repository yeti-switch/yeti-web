# frozen_string_literal: true

module ActiveAdminPages
  class IntervalCdrItemsIndexPage < ActiveAdminPageObjects::Page
    set_url '/report_interval_cdrs/{report_interval_cdr_id}/interval_items{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end
end
