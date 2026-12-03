# frozen_string_literal: true

module ActiveAdminPages
  class CdrsIndexPage < ActiveAdminPageObjects::Page
    set_url '/cdrs{?query*}'

    section :table, ActiveAdminPageObjects::Table
    section :filters, ActiveAdminPageObjects::Filters
  end

  class CdrsShowPage < ActiveAdminPageObjects::Page
    set_url '/cdrs/{id}'

    section :tabs, ActiveAdminPageObjects::Tabs

    # The Attempts panel holds a table_for, which has no index_table class.
    def attempts_table
      ActiveAdminPageObjects::Table.new(self, panel('Attempts').body.find('table'))
    end

    def general_attributes_table
      tab_attributes_table('General Information')
    end

    def routing_attributes_table
      tab_attributes_table('Routing&Billing information')
    end

    private

    def tab_attributes_table(label)
      ActiveAdminPageObjects::AttributesTable.new(self, tabs.body(label).find(:active_admin, :attributes_table))
    end
  end
end
