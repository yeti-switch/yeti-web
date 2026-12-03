# frozen_string_literal: true

module ActiveAdminPages
  class DisconnectPoliciesIndexPage < ActiveAdminPageObjects::Page
    set_url '/disconnect_policies{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end

  class DisconnectPoliciesFormPage < ActiveAdminPageObjects::Page
    set_url '/disconnect_policies{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
