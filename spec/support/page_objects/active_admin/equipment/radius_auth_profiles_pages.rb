# frozen_string_literal: true

module ActiveAdminPages
  class RadiusAuthProfilesIndexPage < ActiveAdminPageObjects::Page
    set_url '/equipment_radius_auth_profiles{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end

  class RadiusAuthProfilesFormPage < ActiveAdminPageObjects::Page
    set_url '/equipment_radius_auth_profiles{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
