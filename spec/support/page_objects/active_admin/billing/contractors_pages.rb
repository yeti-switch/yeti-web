# frozen_string_literal: true

module ActiveAdminPages
  class ContractorsIndexPage < ActiveAdminPageObjects::Page
    set_url '/contractors{?query*}'

    section :table, ActiveAdminPageObjects::Table
    section :filters, ActiveAdminPageObjects::Filters
  end

  class ContractorsShowPage < ActiveAdminPageObjects::Page
    set_url '/contractors/{id}'

    section :attributes_table, ActiveAdminPageObjects::AttributesTable
  end

  class ContractorsFormPage < ActiveAdminPageObjects::Page
    set_url '/contractors{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
