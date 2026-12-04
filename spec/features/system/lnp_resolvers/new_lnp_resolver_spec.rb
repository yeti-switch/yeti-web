# frozen_string_literal: true

RSpec.describe 'Create new Lnp Resolver', type: :feature, js: true do
  subject do
    form_page.form.submit
  end

  include_context :login_as_admin
  let(:form_page) { ActiveAdminPages::LnpResolversFormPage.new }

  before do
    visit new_system_lnp_resolver_path

    form_page.form.field(:name).fill('test')
    form_page.form.field(:address).fill('example.com')
    form_page.form.field(:port).fill('1234')
  end

  it 'creates record' do
    subject
    record = System::LnpResolver.last
    expect(record).to be_present
    expect(record).to have_attributes(
      name: 'test',
      address: 'example.com',
      port: 1234
    )
  end

  include_examples :changes_records_qty_of, System::LnpResolver, by: 1
  include_examples :shows_flash_message, :notice, 'Lnp resolver was successfully created.'
end
