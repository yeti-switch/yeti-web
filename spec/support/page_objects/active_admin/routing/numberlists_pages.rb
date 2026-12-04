# frozen_string_literal: true

module ActiveAdminPages
  class NumberlistsIndexPage < ActiveAdminPageObjects::Page
    set_url '/numberlists{?query*}'

    section :table, ActiveAdminPageObjects::Table
    section :filters, ActiveAdminPageObjects::Filters
  end

  class NumberlistsFormPage < ActiveAdminPageObjects::Page
    set_url '/numberlists{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
