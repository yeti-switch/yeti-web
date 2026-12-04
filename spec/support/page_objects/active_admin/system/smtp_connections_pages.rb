# frozen_string_literal: true

module ActiveAdminPages
  class SmtpConnectionsIndexPage < ActiveAdminPageObjects::Page
    set_url '/system_smtp_connections{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end

  class SmtpConnectionsFormPage < ActiveAdminPageObjects::Page
    set_url '/system_smtp_connections{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
