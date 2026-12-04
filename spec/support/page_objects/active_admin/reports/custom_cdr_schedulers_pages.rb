# frozen_string_literal: true

module ActiveAdminPages
  class CustomCdrSchedulersIndexPage < ActiveAdminPageObjects::Page
    set_url '/custom_cdr_schedulers{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end

  class CustomCdrSchedulersFormPage < ActiveAdminPageObjects::Page
    set_url '/custom_cdr_schedulers{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
