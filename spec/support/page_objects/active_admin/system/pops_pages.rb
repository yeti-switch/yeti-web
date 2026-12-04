# frozen_string_literal: true

module ActiveAdminPages
  class PopsIndexPage < ActiveAdminPageObjects::Page
    set_url '/pops{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end

  class PopsFormPage < ActiveAdminPageObjects::Page
    set_url '/pops{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
