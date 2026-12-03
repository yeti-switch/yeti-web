# frozen_string_literal: true

RSpec.describe 'Equipment Registrations index' do
  subject do
    visit equipment_registrations_path
    filter_records!
  end

  include_context :login_as_admin
  let(:index_page) { ActiveAdminPages::RegistrationsIndexPage.new }
  let(:filter_records!) { nil }
  let!(:registrations) do
    create_list(:registration, 2, :filled)
  end

  it 'shows table' do
    subject

    expect(index_page.table).to have_rows(count: registrations.size)
    registrations.each do |registration|
      expect(index_page.table).to have_row_with(:id, registration.id.to_s)
      expect(index_page.table).to have_row_with(:sip_interface_name, /#{Regexp.escape(registration.sip_interface_name)}/)
    end
  end

  context 'when filter by sip_interface_name' do
    let(:target_registration) { registrations.first }

    let(:filter_records!) do
      index_page.filters.filter(:sip_interface_name).fill_in(with: target_registration.sip_interface_name)
      index_page.filters.submit
    end

    it 'shows table' do
      subject

      expect(index_page.filters.filter(:sip_interface_name)).to have_value(target_registration.sip_interface_name)
      expect(index_page.table).to have_rows(count: 1)
      expect(index_page.table).to have_row_with(:id, target_registration.id.to_s)
      expect(index_page.table).to have_row_with(:sip_interface_name, /#{Regexp.escape(target_registration.sip_interface_name)}/)
    end
  end
end
