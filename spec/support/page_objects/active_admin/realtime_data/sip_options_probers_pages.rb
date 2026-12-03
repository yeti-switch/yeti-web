# frozen_string_literal: true

module ActiveAdminPages
  class SipOptionsProbersIndexPage < ActiveAdminPageObjects::Page
    set_url '/sip_options_probers{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end
end
