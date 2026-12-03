# frozen_string_literal: true

RSpec.describe 'Billing Service Types Edit', js: true, bullet: [:n] do
  subject do
    visit edit_service_type_path(record.id)
    fill_form!
    form_page.form.submit
  end

  include_context :login_as_admin

  let(:form_page) { ActiveAdminPages::ServiceTypesFormPage.new }
  let(:show_page) { ActiveAdminPages::ServiceTypesShowPage.new }
  let(:fill_form!) do
    fill_in 'Name', with: attributes[:name]
  end
  let(:attributes) do
    { name: 'Test new' }
  end
  let!(:record) { create(:service_type, record_attrs) }
  let(:record_attrs) { {} }

  it 'updates service type' do
    old_attrs = record.attributes.symbolize_keys
    subject
    expect(form_page.flashes).to have_flash(:notice, exact_text: 'Service type was successfully updated.')
    expect(record.reload).to have_attributes(
                              **old_attrs,
                              name: attributes[:name]
                            )
    expect(page).to have_current_path service_type_path(record.id)
    expect(show_page.attributes_table).to have_row(:id, exact_text: record.id.to_s)
  end

  context 'with empty name' do
    let(:attributes) do
      { name: '' }
    end

    it 'does not update service type' do
      expect {
        subject
        expect(form_page.form).to have_exact_semantic_errors("Name can't be blank")
      }.not_to change { record.reload.attributes }
      expect(page).to have_current_path service_type_path(record.id)
      expect(page).to have_field 'Name', with: ''
    end
  end
end
