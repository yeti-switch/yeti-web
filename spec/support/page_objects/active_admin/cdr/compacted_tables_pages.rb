# frozen_string_literal: true

module ActiveAdminPages
  class CompactedTablesIndexPage < ActiveAdminPageObjects::Page
    set_url '/compacted_tables{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end
end
