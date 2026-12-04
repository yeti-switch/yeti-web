# frozen_string_literal: true

module ActiveAdminPages
  class CdrConfigsShowPage < ActiveAdminPageObjects::Page
    set_url '/system_cdr_configs/{id}'

    section :attributes_table, ActiveAdminPageObjects::AttributesTable
  end
end
