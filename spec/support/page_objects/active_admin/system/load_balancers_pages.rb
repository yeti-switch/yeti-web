# frozen_string_literal: true

module ActiveAdminPages
  class LoadBalancersIndexPage < ActiveAdminPageObjects::Page
    set_url '/system_load_balancers{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end

  class LoadBalancersFormPage < ActiveAdminPageObjects::Page
    set_url '/system_load_balancers{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
