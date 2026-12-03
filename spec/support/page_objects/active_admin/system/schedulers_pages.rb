# frozen_string_literal: true

module ActiveAdminPages
  class SchedulersIndexPage < ActiveAdminPageObjects::Page
    set_url '/system_schedulers{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end
end
