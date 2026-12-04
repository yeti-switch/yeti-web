# frozen_string_literal: true

module ActiveAdminPages
  class RoutingTagDetectionRuleImportsIndexPage < ActiveAdminPageObjects::Page
    set_url '/routing_tag_detection_rule_imports{?query*}'

    section :table, ActiveAdminPageObjects::Table
    section :filters, ActiveAdminPageObjects::Filters
  end
end
