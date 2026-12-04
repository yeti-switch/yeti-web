# frozen_string_literal: true

RSpec.describe 'Create new Sensor', type: :feature, js: true do
  subject do
    form_page.form.submit
  end

  include_context :login_as_admin
  let(:form_page) { ActiveAdminPages::SensorsFormPage.new }

  let(:sensor_mode) { System::SensorMode.find(System::SensorMode::IP_IP) }
  before do
    visit new_system_sensor_path

    form_page.form.field(:name).fill('test')
    form_page.form.field(:mode).fill(sensor_mode.name)
    form_page.form.field(:target_ip).fill('192.18.100.7')
    form_page.form.field(:source_ip).fill('192.18.100.6')
  end

  it 'creates record' do
    subject
    record = System::Sensor.last
    expect(record).to be_present
    expect(record).to have_attributes(
      name: 'test',
      mode_id: sensor_mode.id,
      source_ip: '192.18.100.6',
      target_ip: '192.18.100.7'
    )
  end

  include_examples :changes_records_qty_of, System::Sensor, by: 1
  include_examples :shows_flash_message, :notice, 'Sensor was successfully created.'
end
