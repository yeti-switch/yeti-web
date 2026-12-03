# frozen_string_literal: true

module ActiveAdminPages
  class RealtimeTerminationDistributionsIndexPage < ActiveAdminPageObjects::Page
    set_url '/report_realtime_termination_distributions{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end
end
