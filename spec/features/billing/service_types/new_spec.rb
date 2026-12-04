# frozen_string_literal: true

RSpec.describe 'Billing Service Types New', js: true, bullet: [:n] do
  subject do
    visit new_service_type_path
    fill_form!
    form_page.form.submit
  end

  include_context :login_as_admin

  let(:form_page) { ActiveAdminPages::ServiceTypesFormPage.new }
  let(:show_page) { ActiveAdminPages::ServiceTypesShowPage.new }
  let(:fill_form!) do
    fill_in 'Name', with: attributes[:name]
    fill_in_tom_select 'Provisioning class', with: attributes[:provisioning_class]
    fill_in 'Variables', with: attributes[:variables_json]
    fill_in 'Ui type', with: 'phone_systems'
    check 'Force renew' if attributes[:force_renew]
  end
  let(:attributes) do
    {
      name: 'Test',
      force_renew: true,
      provisioning_class: 'Billing::Provisioning::Logging',
      variables_json: '{"key": "value"}',
      ui_type: 'phone_systems'
    }
  end

  it 'creates service type' do
    expect {
      subject
      expect(form_page.flashes).to have_flash(:notice, exact_text: 'Service type was successfully created.')
    }.to change { Billing::ServiceType.count }.by(1)
    service_type = Billing::ServiceType.last
    expect(service_type).to have_attributes(
                              name: attributes[:name],
                              force_renew: true,
                              provisioning_class: attributes[:provisioning_class],
                              variables: JSON.parse(attributes[:variables_json]),
                              ui_type: attributes[:ui_type]
                            )
    expect(page).to have_current_path service_type_path(service_type)
    expect(show_page.attributes_table).to have_row(:id, exact_text: service_type.id.to_s)
  end

  context 'without variables' do
    let(:attributes) do
      super().merge variables_json: ''
    end

    it 'creates service type' do
      expect {
        subject
        expect(form_page.flashes).to have_flash(:notice, exact_text: 'Service type was successfully created.')
      }.to change { Billing::ServiceType.count }.by(1)
      service_type = Billing::ServiceType.last
      expect(service_type).to have_attributes(
                                name: attributes[:name],
                                force_renew: true,
                                provisioning_class: attributes[:provisioning_class],
                                variables: nil
                              )
      expect(page).to have_current_path service_type_path(service_type)
      expect(show_page.attributes_table).to have_row(:id, exact_text: service_type.id.to_s)
    end
  end

  context 'with invalid variables JSON' do
    let(:attributes) do
      super().merge variables_json: '{"qwe'
    end

    it 'does not create service type' do
      expect {
        subject
        expect(form_page.form).to have_exact_semantic_errors('Variables must be a JSON object or empty')
      }.not_to change { Billing::ServiceType.count }
      expect(page).to have_current_path service_types_path
      expect(page).to have_field 'Name', with: attributes[:name]
    end
  end

  context 'with empty form' do
    let(:fill_form!) { nil }

    it 'does not create service type' do
      expect {
        subject
        expect(form_page.form).to have_exact_semantic_errors(
                                    "Name can't be blank",
                                    "Provisioning class can't be blank"
                                  )
      }.not_to change { Billing::ServiceType.count }
      expect(page).to have_current_path service_types_path
      expect(page).to have_field 'Name', with: ''
    end
  end
end
