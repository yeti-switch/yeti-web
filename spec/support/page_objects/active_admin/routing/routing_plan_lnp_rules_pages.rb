# frozen_string_literal: true

module ActiveAdminPages
  class RoutingPlanLnpRulesIndexPage < ActiveAdminPageObjects::Page
    set_url '/lnp_routing_plan_lnp_rules{?query*}'

    section :table, ActiveAdminPageObjects::Table
    section :filters, ActiveAdminPageObjects::Filters
  end

  class RoutingPlanLnpRulesFormPage < ActiveAdminPageObjects::Page
    set_url '/lnp_routing_plan_lnp_rules{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
