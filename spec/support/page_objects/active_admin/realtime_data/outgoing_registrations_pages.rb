# frozen_string_literal: true

module ActiveAdminPages
  class OutgoingRegistrationsIndexPage < ActiveAdminPageObjects::Page
    set_url '/outgoing_registrations{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end
end
