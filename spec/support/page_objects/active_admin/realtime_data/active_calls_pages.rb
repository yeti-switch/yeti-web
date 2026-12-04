# frozen_string_literal: true

module ActiveAdminPages
  class ActiveCallsIndexPage < ActiveAdminPageObjects::Page
    set_url '/active_calls{?query*}'

    section :table, ActiveAdminPageObjects::Table
    section :filters, ActiveAdminPageObjects::Filters
    section :batch_actions, ActiveAdminPageObjects::BatchActions
  end
end
