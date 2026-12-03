# frozen_string_literal: true

module ActiveAdminPages
  class OauthAccessTokensIndexPage < ActiveAdminPageObjects::Page
    set_url '/oauth_access_tokens{?query*}'

    section :table, ActiveAdminPageObjects::Table
    section :filters, ActiveAdminPageObjects::Filters
  end
end
