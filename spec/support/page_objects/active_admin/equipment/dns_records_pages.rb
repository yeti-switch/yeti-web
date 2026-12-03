# frozen_string_literal: true

module ActiveAdminPages
  class DnsRecordsIndexPage < ActiveAdminPageObjects::Page
    set_url '/equipment_dns_records{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end

  class DnsRecordsFormPage < ActiveAdminPageObjects::Page
    set_url '/equipment_dns_records{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
