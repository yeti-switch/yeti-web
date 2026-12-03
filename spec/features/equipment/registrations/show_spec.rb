# frozen_string_literal: true

RSpec.describe 'Equipment Registrations show', js: true do
  subject do
    visit equipment_registration_path(registration.id)
  end

  include_context :login_as_admin
  let(:show_page) { ActiveAdminPages::RegistrationsShowPage.new }
  let!(:registration) { create(:registration, :filled) }

  it 'shows details' do
    subject

    expect(show_page.attributes_table).to have_row(:id, exact_text: registration.id.to_s)
    expect(show_page.attributes_table).to have_row(:sip_interface_name, exact_text: registration.sip_interface_name)
  end
end
