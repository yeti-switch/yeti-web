# frozen_string_literal: true

module ActiveAdminPages
  class DialpeerImportsIndexPage < ActiveAdminPageObjects::Page
    set_url '/dialpeer_imports{?query*}'

    section :table, ActiveAdminPageObjects::Table
    section :batch_actions, ActiveAdminPageObjects::BatchActions
  end
end
