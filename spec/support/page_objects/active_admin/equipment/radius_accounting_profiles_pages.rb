# frozen_string_literal: true

module ActiveAdminPages
  class RadiusAccountingProfilesIndexPage < ActiveAdminPageObjects::Page
    set_url '/equipment_radius_accounting_profiles{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end

  class RadiusAccountingProfilesFormPage < ActiveAdminPageObjects::Page
    set_url '/equipment_radius_accounting_profiles{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
