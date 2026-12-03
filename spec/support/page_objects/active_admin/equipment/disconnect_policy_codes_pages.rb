# frozen_string_literal: true

module ActiveAdminPages
  class DisconnectPolicyCodesIndexPage < ActiveAdminPageObjects::Page
    set_url '/disconnect_policy_codes{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end

  class DisconnectPolicyCodesFormPage < ActiveAdminPageObjects::Page
    set_url '/disconnect_policy_codes{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
