# frozen_string_literal: true

module ActiveAdminPages
  class DialpeersIndexPage < ActiveAdminPageObjects::Page
    set_url '/dialpeers{?query*}'

    section :table, ActiveAdminPageObjects::Table
    section :filters, ActiveAdminPageObjects::Filters
  end

  class DialpeersShowPage < ActiveAdminPageObjects::Page
    set_url '/dialpeers/{id}'

    section :attributes_table, ActiveAdminPageObjects::AttributesTable
  end

  class DialpeersFormPage < ActiveAdminPageObjects::Page
    set_url '/dialpeers{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
