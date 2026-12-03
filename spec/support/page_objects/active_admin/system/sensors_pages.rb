# frozen_string_literal: true

module ActiveAdminPages
  class SensorsIndexPage < ActiveAdminPageObjects::Page
    set_url '/system_sensors{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end

  class SensorsFormPage < ActiveAdminPageObjects::Page
    set_url '/system_sensors{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
