# frozen_string_literal: true

module ActiveAdminPages
  class RoutingPlanStaticRouteBatchCreatorsFormPage < ActiveAdminPageObjects::Page
    set_url '/routing_plan_static_route_batch_creators{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
