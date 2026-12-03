# frozen_string_literal: true

module ActiveAdminPages
  class CustomerTrafficsIndexPage < ActiveAdminPageObjects::Page
    set_url '/customer_traffics{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end

  class CustomerTrafficsFormPage < ActiveAdminPageObjects::Page
    set_url '/customer_traffics{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
