# frozen_string_literal: true

module ActiveAdminPages
  class CronJobsIndexPage < ActiveAdminPageObjects::Page
    set_url '/cron_jobs{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end

  class CronJobsShowPage < ActiveAdminPageObjects::Page
    set_url '/cron_jobs/{id}'

    section :attributes_table, ActiveAdminPageObjects::AttributesTable
  end
end
