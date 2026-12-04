# frozen_string_literal: true

module ActiveAdminPages
  class EmailLogsIndexPage < ActiveAdminPageObjects::Page
    set_url '/log_email_logs{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end

  class EmailLogsShowPage < ActiveAdminPageObjects::Page
    set_url '/log_email_logs/{id}'

    section :attributes_table, ActiveAdminPageObjects::AttributesTable
  end
end
