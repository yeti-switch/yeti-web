# frozen_string_literal: true

module ActiveAdminPages
  class DestinationNextRatesIndexPage < ActiveAdminPageObjects::Page
    set_url '/destination_next_rates{?query*}'

    section :table, ActiveAdminPageObjects::Table
    section :filters, ActiveAdminPageObjects::Filters
    section :batch_actions, ActiveAdminPageObjects::BatchActions
  end

  class DestinationNextRatesFormPage < ActiveAdminPageObjects::Page
    set_url '/destinations/{destination_id}/destination_next_rates{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
