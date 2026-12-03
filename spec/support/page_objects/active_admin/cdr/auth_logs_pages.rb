# frozen_string_literal: true

module ActiveAdminPages
  class AuthLogsIndexPage < ActiveAdminPageObjects::Page
    set_url '/auth_logs{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end
end
