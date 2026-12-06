# frozen_string_literal: true

RSpec.describe 'Equipment Registrations new', js: true do
  subject do
    visit new_equipment_registration_path
    fill_form!
    form_page.form.submit
  end

  include_context :login_as_admin
  let(:form_page) { ActiveAdminPages::RegistrationsFormPage.new }

  context 'without filled inputs' do
    let(:fill_form!) { nil }

    it 'does not create an registration' do
      expect {
        subject
        expect(form_page.form).to have_semantic_errors
      }.to_not change { Equipment::Registration.count }

      expect(form_page.form.semantic_errors.size).to eq(4)
      expect(form_page.form).to have_semantic_errors("Name can't be blank")
      expect(form_page.form).to have_semantic_errors("Domain can't be blank")
      expect(form_page.form).to have_semantic_errors('Contact is invalid')
      expect(form_page.form).to have_semantic_errors("Username can't be blank")
    end
  end

  let(:fill_form!) do
    form_page.form.field(:name).fill('Registration test')
    form_page.form.field(:domain).fill('reg.example.com')
    form_page.form.field(:contact).fill('sip:test.reg.com')
    form_page.form.field(:username).fill('test.reg')
  end

  context 'when fill required fields' do
    it 'creates registration' do
      expect {
        subject
        expect(form_page.flashes).to have_flash(:notice, 'Registration was successfully created.')
      }.to change { Equipment::Registration.count }.by(1)
      registration = Equipment::Registration.last!
      expect(registration).to have_attributes(
                                name: 'Registration test',
                                domain: 'reg.example.com',
                                contact: 'sip:test.reg.com',
                                username: 'test.reg',
                                sip_interface_name: '',
                                auth_realm: nil,
                                pop: nil,
                                node: nil,
                                transport_protocol: Equipment::TransportProtocol.find_by!(name: 'UDP'),
                                sip_schema_id: 1
                              )
    end
  end

  context 'when fill sip_interface_name too' do
    let(:fill_form!) do
      super()
      form_page.form.field(:sip_interface_name).fill('sip.test')
    end

    it 'creates registration' do
      expect {
        subject
        expect(form_page.flashes).to have_flash(:notice, 'Registration was successfully created.')
      }.to change { Equipment::Registration.count }.by(1)
      registration = Equipment::Registration.last!
      expect(registration).to have_attributes(
                                name: 'Registration test',
                                domain: 'reg.example.com',
                                contact: 'sip:test.reg.com',
                                username: 'test.reg',
                                sip_interface_name: 'sip.test'
                              )
    end
  end
  context 'when fill auth_realm too' do
    let(:fill_form!) do
      super()
      form_page.form.field(:auth_realm).fill('pbx.example.com')
    end

    it 'creates registration' do
      expect {
        subject
        expect(form_page.flashes).to have_flash(:notice, 'Registration was successfully created.')
      }.to change { Equipment::Registration.count }.by(1)
      expect(Equipment::Registration.last!).to have_attributes(auth_realm: 'pbx.example.com')
    end
  end
end
