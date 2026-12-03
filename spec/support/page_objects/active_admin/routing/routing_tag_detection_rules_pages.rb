# frozen_string_literal: true

module ActiveAdminPages
  class RoutingTagDetectionRulesIndexPage < ActiveAdminPageObjects::Page
    set_url '/routing_routing_tag_detection_rules{?query*}'

    section :table, ActiveAdminPageObjects::Table
    section :filters, ActiveAdminPageObjects::Filters
  end

  class RoutingTagDetectionRulesFormPage < ActiveAdminPageObjects::Page
    set_url '/routing_routing_tag_detection_rules{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
