# frozen_string_literal: true

module ActiveAdminPages
  class RateGroupsIndexPage < ActiveAdminPageObjects::Page
    set_url '/routing_rate_groups{?query*}'

    section :table, ActiveAdminPageObjects::Table
    section :filters, ActiveAdminPageObjects::Filters
  end
end
