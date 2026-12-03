# frozen_string_literal: true

module ActiveAdminPages
  class ApiLogsIndexPage < ActiveAdminPageObjects::Page
    set_url '/api_logs{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end

  class ApiLogsShowPage < ActiveAdminPageObjects::Page
    set_url '/api_logs/{id}'

    section :attributes_table, ActiveAdminPageObjects::AttributesTable
  end
end
