# frozen_string_literal: true

module ActiveAdminPages
  class RoutingGroupsIndexPage < ActiveAdminPageObjects::Page
    set_url '/routing_routing_groups{?query*}'

    section :table, ActiveAdminPageObjects::Table
    section :filters, ActiveAdminPageObjects::Filters
  end

  class RoutingGroupsShowPage < ActiveAdminPageObjects::Page
    set_url '/routing_routing_groups/{id}'

    section :attributes_table, ActiveAdminPageObjects::AttributesTable
  end

  class RoutingGroupsFormPage < ActiveAdminPageObjects::Page
    set_url '/routing_routing_groups{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
