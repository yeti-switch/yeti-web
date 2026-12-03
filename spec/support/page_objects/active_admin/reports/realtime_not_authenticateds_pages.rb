# frozen_string_literal: true

module ActiveAdminPages
  class RealtimeNotAuthenticatedsIndexPage < ActiveAdminPageObjects::Page
    set_url '/report_realtime_not_authenticateds{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end
end
