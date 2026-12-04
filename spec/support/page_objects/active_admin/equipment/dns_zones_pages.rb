# frozen_string_literal: true

module ActiveAdminPages
  class DnsZonesIndexPage < ActiveAdminPageObjects::Page
    set_url '/equipment_dns_zones{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end

  class DnsZonesFormPage < ActiveAdminPageObjects::Page
    set_url '/equipment_dns_zones{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
