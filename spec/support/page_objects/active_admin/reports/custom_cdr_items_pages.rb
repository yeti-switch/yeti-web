# frozen_string_literal: true

module ActiveAdminPages
  class CustomCdrItemsIndexPage < ActiveAdminPageObjects::Page
    set_url '/custom_cdrs/{custom_cdr_id}/custom_items{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end
end
