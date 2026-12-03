# frozen_string_literal: true

module ActiveAdminPages
  class BackgroundTasksIndexPage < ActiveAdminPageObjects::Page
    set_url '/background_tasks{?query*}'

    section :table, ActiveAdminPageObjects::Table
    section :batch_actions, ActiveAdminPageObjects::BatchActions
  end

  class BackgroundTasksShowPage < ActiveAdminPageObjects::Page
    set_url '/background_tasks/{id}'

    section :attributes_table, ActiveAdminPageObjects::AttributesTable
  end
end
