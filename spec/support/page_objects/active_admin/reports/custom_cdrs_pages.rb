# frozen_string_literal: true

module ActiveAdminPages
  class CustomCdrsIndexPage < ActiveAdminPageObjects::Page
    set_url '/custom_cdrs{?query*}'

    section :table, ActiveAdminPageObjects::Table
    section :filters, ActiveAdminPageObjects::Filters
  end

  class CustomCdrsFormPage < ActiveAdminPageObjects::Page
    set_url '/custom_cdrs{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
