# frozen_string_literal: true

module ActiveAdminPages
  class CustomerPortalAccessProfilesFormPage < ActiveAdminPageObjects::Page
    set_url '/customer_portal_access_profiles{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
