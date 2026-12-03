# frozen_string_literal: true

module ActiveAdminPages
  class DisconnectCodesIndexPage < ActiveAdminPageObjects::Page
    set_url '/disconnect_codes{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end
end
