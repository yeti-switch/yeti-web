# frozen_string_literal: true

module ActiveAdminPages
  class PricelistItemsIndexPage < ActiveAdminPageObjects::Page
    set_url '/rate_management_pricelists/{pricelist_id}/pricelist_items{?query*}'

    section :table, ActiveAdminPageObjects::Table
    section :batch_actions, ActiveAdminPageObjects::BatchActions
    section :pricelist_attributes, ActiveAdminPageObjects::AttributesTable, :active_admin_sidebar, 'Rate Management Pricelist'
  end
end
