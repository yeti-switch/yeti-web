# frozen_string_literal: true

module ActiveAdminPages
  class RoutingGroupDuplicatorsFormPage < ActiveAdminPageObjects::Page
    set_url '/routing_group_duplicators{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
