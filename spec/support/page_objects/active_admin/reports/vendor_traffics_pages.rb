# frozen_string_literal: true

module ActiveAdminPages
  class VendorTrafficsIndexPage < ActiveAdminPageObjects::Page
    set_url '/vendor_traffics{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end

  class VendorTrafficsFormPage < ActiveAdminPageObjects::Page
    set_url '/vendor_traffics{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
