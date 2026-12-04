# frozen_string_literal: true

module ActiveAdminPages
  class RateGroupDuplicatorsFormPage < ActiveAdminPageObjects::Page
    set_url '/routing_rate_group_duplicators{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
