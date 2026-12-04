# frozen_string_literal: true

module ActiveAdminPages
  class VendorTrafficSchedulersIndexPage < ActiveAdminPageObjects::Page
    set_url '/vendor_traffic_schedulers{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end

  class VendorTrafficSchedulersFormPage < ActiveAdminPageObjects::Page
    set_url '/vendor_traffic_schedulers{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
