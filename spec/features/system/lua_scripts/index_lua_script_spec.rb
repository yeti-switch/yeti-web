# frozen_string_literal: true

RSpec.describe 'Index System Lua Scripts', type: :feature do
  include_context :login_as_admin
  let(:index_page) { ActiveAdminPages::LuaScriptsIndexPage.new }

  it 'n+1 checks' do
    system_lua_scripts = create_list(:lua_script, 2, :filled)
    visit system_lua_scripts_path
    system_lua_scripts.each do |system_lua_script|
      expect(index_page.table.row(system_lua_script.id)).to have_cell(:id, exact_text: system_lua_script.id.to_s)
    end
  end
end
