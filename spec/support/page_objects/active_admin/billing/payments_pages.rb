# frozen_string_literal: true

module ActiveAdminPages
  class PaymentsIndexPage < ActiveAdminPageObjects::Page
    set_url '/payments{?query*}'

    section :table, ActiveAdminPageObjects::Table
    section :filters, ActiveAdminPageObjects::Filters
  end

  class PaymentsShowPage < ActiveAdminPageObjects::Page
    set_url '/payments/{id}'

    section :attributes_table, ActiveAdminPageObjects::AttributesTable
    section :tabs, ActiveAdminPageObjects::Tabs
  end

  class PaymentsFormPage < ActiveAdminPageObjects::Page
    set_url '/payments{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
