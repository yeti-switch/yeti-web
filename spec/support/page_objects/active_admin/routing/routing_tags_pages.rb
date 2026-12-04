# frozen_string_literal: true

module ActiveAdminPages
  class RoutingTagsIndexPage < ActiveAdminPageObjects::Page
    set_url '/routing_routing_tags{?query*}'

    section :table, ActiveAdminPageObjects::Table
    section :filters, ActiveAdminPageObjects::Filters
    section :batch_actions, ActiveAdminPageObjects::BatchActions
  end

  class RoutingTagsFormPage < ActiveAdminPageObjects::Page
    set_url '/routing_routing_tags{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
