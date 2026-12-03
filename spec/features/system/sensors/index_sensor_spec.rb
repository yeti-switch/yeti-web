# frozen_string_literal: true

RSpec.describe 'Index System Sensors', type: :feature do
  include_context :login_as_admin
  let(:index_page) { ActiveAdminPages::SensorsIndexPage.new }

  it 'n+1 checks' do
    system_sensors = create_list(:sensor, 2, :filled)
    visit system_sensors_path
    system_sensors.each do |system_sensor|
      expect(index_page.table.row(system_sensor.id)).to have_cell(:id, exact_text: system_sensor.id.to_s)
    end
  end
end
