# frozen_string_literal: true

module ActiveAdminPages
  class NumberlistItemImportsIndexPage < ActiveAdminPageObjects::Page
    set_url '/numberlist_item_imports{?query*}'

    section :table, ActiveAdminPageObjects::Table
    section :filters, ActiveAdminPageObjects::Filters
  end
end
