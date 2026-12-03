# frozen_string_literal: true

module ActiveAdminPages
  class ServiceTypesIndexPage < ActiveAdminPageObjects::Page
    set_url '/service_types{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end

  class ServiceTypesShowPage < ActiveAdminPageObjects::Page
    set_url '/service_types/{id}'

    section :attributes_table, ActiveAdminPageObjects::AttributesTable
  end

  class ServiceTypesFormPage < ActiveAdminPageObjects::Page
    set_url '/service_types{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
