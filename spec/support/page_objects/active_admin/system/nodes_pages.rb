# frozen_string_literal: true

module ActiveAdminPages
  class NodesIndexPage < ActiveAdminPageObjects::Page
    set_url '/nodes{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end

  class NodesFormPage < ActiveAdminPageObjects::Page
    set_url '/nodes{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
