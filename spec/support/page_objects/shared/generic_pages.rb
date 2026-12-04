# frozen_string_literal: true

module PageObjects
  # Any ActiveAdmin page, for the layout: flashes, title, action items, panels.
  class GenericPage < ActiveAdminPageObjects::Page; end

  # Any index page, for shared examples and specs that check only the table.
  class GenericIndexPage < ActiveAdminPageObjects::Page
    section :table, ActiveAdminPageObjects::Table
    section :filters, ActiveAdminPageObjects::Filters
    section :batch_actions, ActiveAdminPageObjects::BatchActions
  end

  # Any show page, for shared examples and specs that check only the attributes.
  class GenericShowPage < ActiveAdminPageObjects::Page
    section :attributes_table, ActiveAdminPageObjects::AttributesTable
    section :tabs, ActiveAdminPageObjects::Tabs
  end

  # Any new or edit page.
  class GenericFormPage < ActiveAdminPageObjects::Page
    section :form, ActiveAdminPageObjects::Form
  end
end
