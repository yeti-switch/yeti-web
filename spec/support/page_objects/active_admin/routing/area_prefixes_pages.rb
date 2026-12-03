# frozen_string_literal: true

module ActiveAdminPages
  class AreaPrefixesIndexPage < ActiveAdminPageObjects::Page
    set_url '/routing_area_prefixes{?query*}'

    section :table, ActiveAdminPageObjects::Table
    section :filters, ActiveAdminPageObjects::Filters
  end

  class AreaPrefixesFormPage < ActiveAdminPageObjects::Page
    set_url '/routing_area_prefixes{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
