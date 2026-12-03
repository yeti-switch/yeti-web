# frozen_string_literal: true

RSpec.describe 'Create new Radius Accounting Profile', type: :feature, js: true do
  subject do
    form_page.form.submit
  end

  include_context :login_as_admin
  let(:form_page) { ActiveAdminPages::RadiusAccountingProfilesFormPage.new }

  before do
    visit new_equipment_radius_accounting_profile_path

    form_page.form.field(:name).fill('test')
    form_page.form.field(:server).fill('example.com')
    form_page.form.field(:port).fill('1234')
    form_page.form.field(:secret).fill('thesecret')
  end

  it 'creates record' do
    subject
    record = Equipment::Radius::AccountingProfile.last
    expect(record).to be_present
    expect(record).to have_attributes(
      name: 'test',
      server: 'example.com',
      port: 1234,
      secret: 'thesecret',
      timeout: 100,
      attempts: 2,
      enable_start_accounting: false,
      enable_interim_accounting: false,
      interim_accounting_interval: 30,
      enable_stop_accounting: true
    )
  end

  include_examples :changes_records_qty_of, Equipment::Radius::AccountingProfile, by: 1
  include_examples :shows_flash_message, :notice, 'Accounting profile was successfully created.'
end
