# frozen_string_literal: true

RSpec.describe 'Create new Dns Record', type: :feature, js: true do
  subject do
    form_page.form.submit
  end

  include_context :login_as_admin
  let(:form_page) { ActiveAdminPages::DnsRecordsFormPage.new }
  let!(:zone) { FactoryBot.create(:dns_zone) }

  before do
    visit new_equipment_dns_record_path

    form_page.form.field(:name).fill('test')
    form_page.form.field(:zone).fill(zone.display_name)
    form_page.form.field(:record_type).fill(Equipment::Dns::Record::RECORD_TYPES.values.first)
    form_page.form.field(:content).fill('ns1.example.com.')
  end

  it 'creates record' do
    subject
    record = Equipment::Dns::Record.last
    expect(record).to be_present
    expect(record).to have_attributes(name: 'test')
  end

  include_examples :changes_records_qty_of, Equipment::Dns::Record, by: 1
  include_examples :shows_flash_message, :notice, 'Record was successfully created.'
end
