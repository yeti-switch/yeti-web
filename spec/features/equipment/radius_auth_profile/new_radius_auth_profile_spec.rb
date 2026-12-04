# frozen_string_literal: true

RSpec.describe 'Create new Radius Auth Profile', type: :feature, js: true do
  subject do
    form_page.form.submit
  end

  include_context :login_as_admin
  let(:form_page) { ActiveAdminPages::RadiusAuthProfilesFormPage.new }

  before do
    visit new_equipment_radius_auth_profile_path

    form_page.form.field(:name).fill('test')
    form_page.form.field(:server).fill('example.com')
    form_page.form.field(:port).fill('1234')
    form_page.form.field(:secret).fill('thesecret')
  end

  it 'creates record' do
    subject
    record = Equipment::Radius::AuthProfile.last
    expect(record).to be_present
    expect(record).to have_attributes(
      name: 'test',
      server: 'example.com',
      port: 1234,
      secret: 'thesecret',
      reject_on_error: true,
      timeout: 100,
      attempts: 2
    )
  end

  include_examples :changes_records_qty_of, Equipment::Radius::AuthProfile, by: 1
  include_examples :shows_flash_message, :notice, 'Auth profile was successfully created.'
end
