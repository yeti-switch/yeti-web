# frozen_string_literal: true

module ActiveAdminPages
  class InvoicesIndexPage < ActiveAdminPageObjects::Page
    set_url '/invoices{?query*}'

    section :table, ActiveAdminPageObjects::Table
    section :batch_actions, ActiveAdminPageObjects::BatchActions
  end

  class InvoicesShowPage < ActiveAdminPageObjects::Page
    set_url '/invoices/{id}'

    section :tabs, ActiveAdminPageObjects::Tabs
    section :services_table, ActiveAdminPageObjects::Table, :active_admin_panel, 'By service'

    # Each panel of the Details tab has its own attributes table.
    def attributes_table
      ActiveAdminPageObjects::AttributesTable.new(self, panel('Details').body.find(:active_admin, :attributes_table))
    end
  end

  class InvoicesFormPage < ActiveAdminPageObjects::Page
    set_url '/invoices{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
