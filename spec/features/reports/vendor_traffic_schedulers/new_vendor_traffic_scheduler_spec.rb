# frozen_string_literal: true

RSpec.describe 'Create new Vendor Traffic Scheduler', type: :feature, js: true do
  subject do
    form_page.form.submit
  end

  include_context :login_as_admin

  let(:form_page) { ActiveAdminPages::VendorTrafficSchedulersFormPage.new }

  let!(:vendor) { FactoryBot.create(:vendor, name: 'John Doe') }
  before do
    FactoryBot.create(:customer)
    FactoryBot.create(:vendor)
    visit new_vendor_traffic_scheduler_path

    form_page.form.field(:period).fill('Hourly')
    form_page.form.field(:vendor_id).fill(vendor.display_name, search: vendor.name)
  end

  it 'creates record' do
    subject
    record = Report::VendorTrafficScheduler.last
    expect(record).to be_present
    expect(record).to have_attributes(
      vendor_id: vendor.id,
      period_id: Report::SchedulerPeriod.find_by!(name: 'Hourly').id,
      send_to: []
    )
  end

  include_examples :changes_records_qty_of, Report::VendorTrafficScheduler, by: 1
  include_examples :shows_flash_message, :notice, 'Vendor traffic scheduler was successfully created.'
end
