# frozen_string_literal: true

module ActiveAdminPages
  class ActiveNodesIndexPage < ActiveAdminPageObjects::Page
    set_url '/realtime_data_active_nodes{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end
end
