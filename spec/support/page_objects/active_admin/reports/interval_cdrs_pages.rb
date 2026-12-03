# frozen_string_literal: true

module ActiveAdminPages
  class IntervalCdrsIndexPage < ActiveAdminPageObjects::Page
    set_url '/report_interval_cdrs{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end

  class IntervalCdrsFormPage < ActiveAdminPageObjects::Page
    set_url '/report_interval_cdrs{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
