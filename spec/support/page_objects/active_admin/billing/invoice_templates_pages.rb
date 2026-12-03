# frozen_string_literal: true

module ActiveAdminPages
  class InvoiceTemplatesIndexPage < ActiveAdminPageObjects::Page
    set_url '/invoice_templates{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end

  class InvoiceTemplatesFormPage < ActiveAdminPageObjects::Page
    set_url '/invoice_templates{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
