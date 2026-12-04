# frozen_string_literal: true

RSpec.describe 'Equipment Registrations edit', js: true do
  subject do
    visit edit_equipment_registration_path(registration.id)
    fill_form!
    form_page.form.submit
  end

  include_context :login_as_admin
  let(:form_page) { ActiveAdminPages::RegistrationsFormPage.new }
  let!(:registration) { create(:registration, :filled) }

  context 'when change sip_interface_name' do
    let(:fill_form!) do
      form_page.form.field(:sip_interface_name).fill('sip.test')
    end

    it 'updates registration' do
      subject
      expect(form_page.flashes).to have_flash(:notice, 'Registration was successfully updated.')
      expect(registration.reload).to have_attributes(
                                sip_interface_name: 'sip.test'
                              )
    end
  end
end
