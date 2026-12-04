# frozen_string_literal: true

module ActiveAdminPages
  class StirShakenTrustedCertificatesIndexPage < ActiveAdminPageObjects::Page
    set_url '/equipment_stir_shaken_trusted_certificates{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end
end
