# frozen_string_literal: true

module ActiveAdminPages
  class RoutesetDiscriminatorsIndexPage < ActiveAdminPageObjects::Page
    set_url '/routing_routeset_discriminators{?query*}'

    section :table, ActiveAdminPageObjects::Table
    section :filters, ActiveAdminPageObjects::Filters
  end

  class RoutesetDiscriminatorsFormPage < ActiveAdminPageObjects::Page
    set_url '/routing_routeset_discriminators{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
