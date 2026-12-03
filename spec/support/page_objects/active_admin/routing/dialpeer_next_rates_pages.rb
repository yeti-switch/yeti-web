# frozen_string_literal: true

module ActiveAdminPages
  class DialpeerNextRatesIndexPage < ActiveAdminPageObjects::Page
    set_url '/dialpeer_next_rates{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end

  class DialpeerNextRatesFormPage < ActiveAdminPageObjects::Page
    set_url '/dialpeer_next_rates{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
