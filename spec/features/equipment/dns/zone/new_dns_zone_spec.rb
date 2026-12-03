# frozen_string_literal: true

RSpec.describe 'Create new Dns Zone', type: :feature, js: true do
  subject do
    form_page.form.submit
  end

  include_context :login_as_admin
  let(:form_page) { ActiveAdminPages::DnsZonesFormPage.new }

  before do
    visit new_equipment_dns_zone_path

    form_page.form.field(:name).fill('test')
    form_page.form.field(:soa_rname).fill('test')
    form_page.form.field(:soa_mname).fill('test')
  end

  it 'creates record' do
    subject
    record = Equipment::Dns::Zone.last
    expect(record).to be_present
    expect(record).to have_attributes(name: 'test')
  end

  include_examples :changes_records_qty_of, Equipment::Dns::Zone, by: 1
  include_examples :shows_flash_message, :notice, 'Zone was successfully created.'
end
