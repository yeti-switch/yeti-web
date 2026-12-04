# frozen_string_literal: true

module ActiveAdminPages
  class LnpResolversIndexPage < ActiveAdminPageObjects::Page
    set_url '/system_lnp_resolvers{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end

  class LnpResolversFormPage < ActiveAdminPageObjects::Page
    set_url '/system_lnp_resolvers{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
