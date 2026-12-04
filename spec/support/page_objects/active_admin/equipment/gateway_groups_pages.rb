# frozen_string_literal: true

module ActiveAdminPages
  class GatewayGroupsIndexPage < ActiveAdminPageObjects::Page
    set_url '/gateway_groups{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end

  class GatewayGroupsFormPage < ActiveAdminPageObjects::Page
    set_url '/gateway_groups{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
