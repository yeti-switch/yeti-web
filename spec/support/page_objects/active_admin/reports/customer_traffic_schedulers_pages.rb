# frozen_string_literal: true

module ActiveAdminPages
  class CustomerTrafficSchedulersIndexPage < ActiveAdminPageObjects::Page
    set_url '/customer_traffic_schedulers{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end

  class CustomerTrafficSchedulersFormPage < ActiveAdminPageObjects::Page
    set_url '/customer_traffic_schedulers{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
