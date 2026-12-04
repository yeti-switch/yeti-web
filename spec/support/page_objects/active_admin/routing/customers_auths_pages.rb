# frozen_string_literal: true

module ActiveAdminPages
  class CustomersAuthsIndexPage < ActiveAdminPageObjects::Page
    set_url '/customers_auths{?query*}'

    section :table, ActiveAdminPageObjects::Table
    section :filters, ActiveAdminPageObjects::Filters
  end

  class CustomersAuthsFormPage < ActiveAdminPageObjects::Page
    set_url '/customers_auths{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
