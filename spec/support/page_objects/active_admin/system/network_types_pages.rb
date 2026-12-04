# frozen_string_literal: true

module ActiveAdminPages
  class NetworkTypesIndexPage < ActiveAdminPageObjects::Page
    set_url '/system_network_types{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end

  class NetworkTypesFormPage < ActiveAdminPageObjects::Page
    set_url '/system_network_types{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
