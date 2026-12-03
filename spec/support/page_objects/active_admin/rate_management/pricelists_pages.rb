# frozen_string_literal: true

module ActiveAdminPages
  class PricelistsIndexPage < ActiveAdminPageObjects::Page
    set_url '/rate_management_pricelists{?query*}'

    section :table, ActiveAdminPageObjects::Table
    section :batch_actions, ActiveAdminPageObjects::BatchActions
  end

  class PricelistsShowPage < ActiveAdminPageObjects::Page
    set_url '/rate_management_pricelists/{id}'
  end

  class PricelistsFormPage < ActiveAdminPageObjects::Page
    set_url '/rate_management_pricelists{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
