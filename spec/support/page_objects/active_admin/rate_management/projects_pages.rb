# frozen_string_literal: true

module ActiveAdminPages
  class ProjectsIndexPage < ActiveAdminPageObjects::Page
    set_url '/rate_management_projects{?query*}'

    section :table, ActiveAdminPageObjects::Table
    section :batch_actions, ActiveAdminPageObjects::BatchActions
  end

  class ProjectsShowPage < ActiveAdminPageObjects::Page
    set_url '/rate_management_projects/{id}'

    section :project_details, ActiveAdminPageObjects::AttributesTable, :active_admin_panel, 'Project details'
    section :scope_attributes, ActiveAdminPageObjects::AttributesTable, :active_admin_panel, 'Scope attributes'
    section :constant_attributes, ActiveAdminPageObjects::AttributesTable, :active_admin_panel, 'Constant attributes'
  end

  class ProjectsFormPage < ActiveAdminPageObjects::Page
    set_url '/rate_management_projects{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
