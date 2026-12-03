# frozen_string_literal: true

module ActiveAdminPages
  class ApiLogConfigsIndexPage < ActiveAdminPageObjects::Page
    set_url '/api_log_configs{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end

  class ApiLogConfigsFormPage < ActiveAdminPageObjects::Page
    set_url '/api_log_configs{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
