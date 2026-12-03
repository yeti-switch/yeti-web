# frozen_string_literal: true

module ActiveAdminPages
  class IntervalCdrSchedulersIndexPage < ActiveAdminPageObjects::Page
    set_url '/interval_cdr_schedulers{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end

  class IntervalCdrSchedulersFormPage < ActiveAdminPageObjects::Page
    set_url '/interval_cdr_schedulers{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
