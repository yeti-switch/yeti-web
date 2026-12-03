# frozen_string_literal: true

module ActiveAdminPages
  class AccountsIndexPage < ActiveAdminPageObjects::Page
    set_url '/accounts{?query*}'

    section :table, ActiveAdminPageObjects::Table
    section :filters, ActiveAdminPageObjects::Filters
  end

  class AccountsShowPage < ActiveAdminPageObjects::Page
    set_url '/accounts/{id}'

    section :attributes_table, ActiveAdminPageObjects::AttributesTable
  end

  class AccountsFormPage < ActiveAdminPageObjects::Page
    set_url '/accounts{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
