# frozen_string_literal: true

module ActiveAdminPages
  class AuditLogItemsIndexPage < ActiveAdminPageObjects::Page
    set_url '/audit_log_items{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end

  class AuditLogItemsShowPage < ActiveAdminPageObjects::Page
    set_url '/audit_log_items/{id}'
  end
end
