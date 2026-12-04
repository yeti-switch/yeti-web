# frozen_string_literal: true

module ActiveAdminPages
  class ServicesIndexPage < ActiveAdminPageObjects::Page
    set_url '/services{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end

  class ServicesShowPage < ActiveAdminPageObjects::Page
    set_url '/services/{id}'

    section :attributes_table, ActiveAdminPageObjects::AttributesTable
  end

  class ServicesFormPage < ActiveAdminPageObjects::Page
    set_url '/services{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end

  class ServicesHistoryPage < ActiveAdminPageObjects::Page
    set_url '/services/{id}/history'
  end
end
