# frozen_string_literal: true

RSpec.describe 'Billing Service Types Show', js: true, bullet: [:n] do
  subject do
    visit service_type_path(record.id)
  end

  include_context :login_as_admin

  let(:show_page) { ActiveAdminPages::ServiceTypesShowPage.new }
  let!(:record) { create(:service_type, record_attrs) }
  let(:record_attrs) { {} }

  it 'displays correct attributes' do
    subject
    expect(show_page.attributes_table).to have_row(:id, exact_text: record.id.to_s)
    expect(show_page.attributes_table).to have_row(:name, exact_text: record.name)
    expect(show_page.attributes_table).to have_row(:provisioning_class, exact_text: record.provisioning_class)
    expect(show_page.panel('Variables').body).to have_text JSON.pretty_generate(record.variables)
  end

  context 'without variables' do
    let(:record_attrs) do
      super().merge variables: nil
    end

    it 'displays correct attributes' do
      subject
      expect(show_page.attributes_table).to have_row(:id, exact_text: record.id.to_s)
      expect(show_page.panel('Variables').body).to have_text 'null'
    end
  end
end
