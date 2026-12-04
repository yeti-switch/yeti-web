# frozen_string_literal: true

module ActiveAdminPages
  class RegistrationsIndexPage < ActiveAdminPageObjects::Page
    set_url '/equipment_registrations{?query*}'

    section :table, ActiveAdminPageObjects::Table
    section :filters, ActiveAdminPageObjects::Filters
  end

  class RegistrationsShowPage < ActiveAdminPageObjects::Page
    set_url '/equipment_registrations/{id}'

    section :attributes_table, ActiveAdminPageObjects::AttributesTable
  end

  class RegistrationsFormPage < ActiveAdminPageObjects::Page
    set_url '/equipment_registrations{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
