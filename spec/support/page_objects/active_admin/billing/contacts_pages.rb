# frozen_string_literal: true

module ActiveAdminPages
  class ContactsIndexPage < ActiveAdminPageObjects::Page
    set_url '/billing_contacts{?query*}'

    section :table, ActiveAdminPageObjects::Table
    section :filters, ActiveAdminPageObjects::Filters
  end

  class ContactsFormPage < ActiveAdminPageObjects::Page
    set_url '/billing_contacts{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
