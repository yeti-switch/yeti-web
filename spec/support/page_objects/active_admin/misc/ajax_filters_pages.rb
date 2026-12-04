# frozen_string_literal: true

module ActiveAdminPages
  class AjaxFiltersIndexPage < ActiveAdminPageObjects::Page
    set_url '/cdrs{?query*}'

    section :filters, ActiveAdminPageObjects::Filters
  end
end
