# frozen_string_literal: true

module ActiveAdminPages
  class CountriesIndexPage < ActiveAdminPageObjects::Page
    set_url '/system_countries{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end
end
