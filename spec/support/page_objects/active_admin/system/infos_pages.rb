# frozen_string_literal: true

module ActiveAdminPages
  class InfoPage < ActiveAdminPageObjects::Page
    set_url '/info'

    # The panel nests attributes tables inside its rows: take the outer one.
    def config_attributes_table
      ActiveAdminPageObjects::AttributesTable.new(self, panel('Yeti-web config').body.find(:active_admin, :attributes_table, match: :first))
    end
  end
end
