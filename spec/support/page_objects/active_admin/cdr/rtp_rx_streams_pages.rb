# frozen_string_literal: true

module ActiveAdminPages
  class RtpRxStreamsIndexPage < ActiveAdminPageObjects::Page
    set_url '/rtp_rx_streams{?query*}'

    section :table, ActiveAdminPageObjects::Table
    section :filters, ActiveAdminPageObjects::Filters
  end
end
