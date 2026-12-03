# frozen_string_literal: true

module ActiveAdminPages
  class ContractorImportsIndexPage < ActiveAdminPageObjects::Page
    set_url '/importing_contractors{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end

  class ContractorImportsFormPage < ActiveAdminPageObjects::Page
    set_url '/contractors/import'

    section :form, ActiveAdminPageObjects::Form
  end
end
