# frozen_string_literal: true

module ActiveAdminPages
  class NetworkPrefixesIndexPage < ActiveAdminPageObjects::Page
    set_url '/system_network_prefixes{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end

  class NetworkPrefixesFormPage < ActiveAdminPageObjects::Page
    set_url '/system_network_prefixes{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
