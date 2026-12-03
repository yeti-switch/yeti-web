# frozen_string_literal: true

module ActiveAdminPages
  class RoutingPlansIndexPage < ActiveAdminPageObjects::Page
    set_url '/routing_routing_plans{?query*}'

    section :table, ActiveAdminPageObjects::Table
    section :filters, ActiveAdminPageObjects::Filters
  end

  class RoutingPlansShowPage < ActiveAdminPageObjects::Page
    set_url '/routing_routing_plans/{id}'

    section :attributes_table, ActiveAdminPageObjects::AttributesTable
  end

  class RoutingPlansFormPage < ActiveAdminPageObjects::Page
    set_url '/routing_routing_plans{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
