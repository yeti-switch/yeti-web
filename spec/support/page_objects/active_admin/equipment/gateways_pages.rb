# frozen_string_literal: true

module ActiveAdminPages
  class GatewaysIndexPage < ActiveAdminPageObjects::Page
    set_url '/gateways{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end

  class GatewaysShowPage < ActiveAdminPageObjects::Page
    set_url '/gateways/{id}'

    section :tabs, ActiveAdminPageObjects::Tabs

    # Every tab has its own attributes table.
    def attributes_table
      ActiveAdminPageObjects::AttributesTable.new(self, tabs.body('General').find(:active_admin, :attributes_table))
    end

    # The Signaling tab has one attributes table per panel.
    def origination_attributes_table
      ActiveAdminPageObjects::AttributesTable.new(self, panel('Origination').body.find(:active_admin, :attributes_table))
    end
  end

  class GatewaysFormPage < ActiveAdminPageObjects::Page
    set_url '/gateways{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
    section :tabs, ActiveAdminPageObjects::Tabs
  end
end
