# frozen_string_literal: true

RSpec.describe 'Create new Lua Script', type: :feature, js: true do
  subject do
    form_page.form.submit
  end

  include_context :login_as_admin
  let(:form_page) { ActiveAdminPages::LuaScriptsFormPage.new }

  before do
    visit new_system_lua_script_path

    form_page.form.field(:name).fill('test')
    form_page.form.field(:source).fill('print("rspec")')
  end

  it 'creates record' do
    subject
    record = System::LuaScript.last
    expect(record).to be_present
    expect(record).to have_attributes(
      name: 'test',
      source: 'print("rspec")'
    )
  end

  include_examples :changes_records_qty_of, System::LuaScript, by: 1
  include_examples :shows_flash_message, :notice, 'Lua script was successfully created.'
end
