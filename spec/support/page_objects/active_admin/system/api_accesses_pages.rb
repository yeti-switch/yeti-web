# frozen_string_literal: true

module ActiveAdminPages
  class ApiAccessesIndexPage < ActiveAdminPageObjects::Page
    set_url '/customer_portal_logins{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end

  class ApiAccessesFormPage < ActiveAdminPageObjects::Page
    set_url '/customer_portal_logins{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
