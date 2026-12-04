# frozen_string_literal: true

module ActiveAdminPages
  class CodecGroupsIndexPage < ActiveAdminPageObjects::Page
    set_url '/codec_groups{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end

  class CodecGroupsFormPage < ActiveAdminPageObjects::Page
    set_url '/codec_groups{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
