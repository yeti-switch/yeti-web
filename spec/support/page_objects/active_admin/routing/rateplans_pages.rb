# frozen_string_literal: true

module ActiveAdminPages
  class RateplansIndexPage < ActiveAdminPageObjects::Page
    set_url '/routing_rateplans{?query*}'

    section :table, ActiveAdminPageObjects::Table
    section :filters, ActiveAdminPageObjects::Filters
  end

  class RateplansShowPage < ActiveAdminPageObjects::Page
    set_url '/routing_rateplans/{id}'

    section :attributes_table, ActiveAdminPageObjects::AttributesTable
  end

  class RateplansFormPage < ActiveAdminPageObjects::Page
    set_url '/routing_rateplans{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
