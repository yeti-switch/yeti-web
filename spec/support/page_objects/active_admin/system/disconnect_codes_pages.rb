# frozen_string_literal: true

module ActiveAdminPages
  class DisconnectCodesIndexPage < ActiveAdminPageObjects::Page
    set_url '/disconnect_codes{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end

  class DisconnectCodesFormPage < ActiveAdminPageObjects::Page
    set_url '/disconnect_codes{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
