# frozen_string_literal: true

module ActiveAdminPages
  class NumberlistItemsIndexPage < ActiveAdminPageObjects::Page
    set_url '/routing_numberlist_items{?query*}'

    section :table, ActiveAdminPageObjects::Table
    section :filters, ActiveAdminPageObjects::Filters
  end

  class NumberlistItemsFormPage < ActiveAdminPageObjects::Page
    set_url '/routing_numberlist_items{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
