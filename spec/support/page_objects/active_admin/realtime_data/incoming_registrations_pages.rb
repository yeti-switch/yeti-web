# frozen_string_literal: true

module ActiveAdminPages
  class IncomingRegistrationsIndexPage < ActiveAdminPageObjects::Page
    set_url '/incoming_registrations{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end
end
