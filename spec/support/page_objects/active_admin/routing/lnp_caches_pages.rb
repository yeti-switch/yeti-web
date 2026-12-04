# frozen_string_literal: true

module ActiveAdminPages
  class LnpCachesIndexPage < ActiveAdminPageObjects::Page
    set_url '/lnp_caches{?query*}'

    section :table, ActiveAdminPageObjects::Table
    section :filters, ActiveAdminPageObjects::Filters
  end
end
