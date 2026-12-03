# frozen_string_literal: true

RSpec.describe 'Create new Network Type', type: :feature, js: true do
  include_context :login_as_admin
  let(:form_page) { ActiveAdminPages::NetworkTypesFormPage.new }

  subject do
    visit new_system_network_type_path

    form_page.form.field(:name).fill('test')
    form_page.form.field(:sorting_priority).fill('30')

    form_page.form.submit
  end

  it 'creates record' do
    subject

    record = System::NetworkType.last
    expect(record).to be_present
    expect(record).to have_attributes(name: 'test', sorting_priority: 30)
  end

  include_examples :changes_records_qty_of, System::NetworkType, by: 1
  include_examples :shows_flash_message, :notice, 'Network type was successfully created.'
end
