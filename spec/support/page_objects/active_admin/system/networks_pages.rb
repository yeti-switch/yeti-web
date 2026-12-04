# frozen_string_literal: true

module ActiveAdminPages
  class NetworksIndexPage < ActiveAdminPageObjects::Page
    set_url '/system_networks{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end

  class NetworksFormPage < ActiveAdminPageObjects::Page
    set_url '/system_networks{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
