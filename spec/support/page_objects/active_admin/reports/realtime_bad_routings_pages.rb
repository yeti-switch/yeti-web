# frozen_string_literal: true

module ActiveAdminPages
  class RealtimeBadRoutingsIndexPage < ActiveAdminPageObjects::Page
    set_url '/report_realtime_bad_routings{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end
end
