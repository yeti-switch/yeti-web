# frozen_string_literal: true

module ActiveAdminPages
  class CustomerAuthStatisticsIndexPage < ActiveAdminPageObjects::Page
    set_url '/customer_auth_statistics{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end
end
