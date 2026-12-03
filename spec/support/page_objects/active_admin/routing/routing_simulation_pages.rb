# frozen_string_literal: true

module ActiveAdminPages
  class RoutingSimulationIndexPage < ActiveAdminPageObjects::Page
    set_url '/routing_simulation'
  end

  class RoutingSimulationFormPage < ActiveAdminPageObjects::Page
    set_url '/routing_simulation'

    section :form, ActiveAdminPageObjects::Form
    section :results_table, ActiveAdminPageObjects::Table, :active_admin_panel, 'results'
  end
end
