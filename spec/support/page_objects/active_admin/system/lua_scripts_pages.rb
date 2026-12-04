# frozen_string_literal: true

module ActiveAdminPages
  class LuaScriptsIndexPage < ActiveAdminPageObjects::Page
    set_url '/system_lua_scripts{?query*}'

    section :table, ActiveAdminPageObjects::Table
  end

  class LuaScriptsFormPage < ActiveAdminPageObjects::Page
    set_url '/system_lua_scripts{/id}{/action}'

    section :form, ActiveAdminPageObjects::Form
  end
end
