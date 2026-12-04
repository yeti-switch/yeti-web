# frozen_string_literal: true

module ActiveAdminPages
  class CdrExportsIndexPage < ActiveAdminPageObjects::Page
    set_url '/cdr_exports{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end

  class CdrExportsShowPage < ActiveAdminPageObjects::Page
    set_url '/cdr_exports/{id}'
  end

  class CdrExportsFormPage < ActiveAdminPageObjects::Page
    set_url '/cdr_exports{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
