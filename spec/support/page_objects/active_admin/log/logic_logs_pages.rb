# frozen_string_literal: true

module ActiveAdminPages
  class LogicLogsIndexPage < ActiveAdminPageObjects::Page
    set_url '/logic_logs{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end
end
