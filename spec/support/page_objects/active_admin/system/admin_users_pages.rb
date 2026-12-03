# frozen_string_literal: true

module ActiveAdminPages
  class AdminUsersIndexPage < ActiveAdminPageObjects::Page
    set_url '/admin_users{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end

  class AdminUsersShowPage < ActiveAdminPageObjects::Page
    set_url '/admin_users/{id}'

    section :attributes_table, ActiveAdminPageObjects::AttributesTable
  end

  class AdminUsersFormPage < ActiveAdminPageObjects::Page
    set_url '/admin_users{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end

  class AdminUsersChangePasswordPage < ActiveAdminPageObjects::Page
    set_url '/admin_users/change_password'

    section :form, ActiveAdminPageObjects::Form
  end
end
