# frozen_string_literal: true

module ActiveAdminPages
  class EventSubscriptionsIndexPage < ActiveAdminPageObjects::Page
    set_url '/event_subscriptions{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end
end
