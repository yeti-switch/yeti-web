# frozen_string_literal: true

module ActiveAdminPages
  class StirShakenSigningCertificatesIndexPage < ActiveAdminPageObjects::Page
    set_url '/equipment_stir_shaken_signing_certificates{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end
end
