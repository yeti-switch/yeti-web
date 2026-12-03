# frozen_string_literal: true

module ActiveAdminPages
  class LnpDatabasesIndexPage < ActiveAdminPageObjects::Page
    set_url '/lnp_databases{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end

  class LnpDatabasesFormPage < ActiveAdminPageObjects::Page
    set_url '/lnp_databases{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
