# frozen_string_literal: true

module ActiveAdminPages
  class PackageCountersIndexPage < ActiveAdminPageObjects::Page
    set_url '/package_counters{?query*}'

    section :table, ActiveAdminPageObjects::Table
    section :filters, ActiveAdminPageObjects::Filters
  end
end
