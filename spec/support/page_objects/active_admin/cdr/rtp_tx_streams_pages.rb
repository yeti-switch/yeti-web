# frozen_string_literal: true

module ActiveAdminPages
  class RtpTxStreamsIndexPage < ActiveAdminPageObjects::Page
    set_url '/rtp_tx_streams{?query*}'

    section :table, ActiveAdminPageObjects::Table
    section :filters, ActiveAdminPageObjects::Filters
  end
end
