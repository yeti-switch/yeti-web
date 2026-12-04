# frozen_string_literal: true

module ActiveAdminPages
  class AreasIndexPage < ActiveAdminPageObjects::Page
    set_url '/routing_areas{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end

  class AreasFormPage < ActiveAdminPageObjects::Page
    set_url '/routing_areas{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
