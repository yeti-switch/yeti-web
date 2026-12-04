# frozen_string_literal: true

module ActiveAdminPages
  class DestinationsIndexPage < ActiveAdminPageObjects::Page
    set_url '/destinations{?query*}'

    section :table, ActiveAdminPageObjects::Table
    section :filters, ActiveAdminPageObjects::Filters
    section :filters_footer, ActiveAdminPageObjects::FiltersFooter
  end

  class DestinationsFormPage < ActiveAdminPageObjects::Page
    set_url '/destinations{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
