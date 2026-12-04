# frozen_string_literal: true

module ActiveAdminPages
  class BalanceNotificationsIndexPage < ActiveAdminPageObjects::Page
    set_url '/log_balance_notifications{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end
end
