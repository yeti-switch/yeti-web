# frozen_string_literal: true

module ActiveAdminPages
  class RoutingPlanStaticRoutesIndexPage < ActiveAdminPageObjects::Page
    set_url '/static_routes{?query*}'

    section :table, ActiveAdminPageObjects::Table
    section :filters, ActiveAdminPageObjects::Filters
  end

  class RoutingPlanStaticRoutesFormPage < ActiveAdminPageObjects::Page
    set_url '/static_routes{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
