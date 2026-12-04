# frozen_string_literal: true

module ActiveAdminPages
  class RealtimeOriginationPerformancesIndexPage < ActiveAdminPageObjects::Page
    set_url '/report_realtime_origination_performances{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end
end
