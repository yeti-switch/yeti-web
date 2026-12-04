# frozen_string_literal: true

module ActiveAdminPages
  class TransactionsIndexPage < ActiveAdminPageObjects::Page
    set_url '/transactions{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end

  class TransactionsShowPage < ActiveAdminPageObjects::Page
    set_url '/transactions/{id}'

    section :attributes_table, ActiveAdminPageObjects::AttributesTable
  end
end
