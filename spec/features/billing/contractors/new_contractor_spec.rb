# frozen_string_literal: true

RSpec.describe 'Create new Contractor', type: :feature, js: false do
  include_context :login_as_admin

  let(:form_page) { ActiveAdminPages::ContractorsFormPage.new }

  before do
    @smtp = create(:smtp_connection)
    visit new_contractor_path
  end

  context 'with filled form' do
    let(:attributes) do
      {
        name: 'Contractor',
        enabled: true,
        vendor: true,
        customer: true,
        description: 'test description',
        address: 'test address',
        phones: '32432432,32432432,3242',
        smtp_connection: @smtp.name

      }
    end

    before do
      attributes.each do |key, value|
        form_page.form.field(key).fill(value)
      end
    end

    it 'creates new contractor succesfully' do
      form_page.form.submit
      expect(form_page.flashes).to have_flash(:notice, 'Contractor was successfully created.')

      expect(Contractor.last).to have_attributes(
        name: attributes[:name],
        enabled: attributes[:enabled],
        vendor: attributes[:vendor],
        customer: attributes[:customer],
        description: attributes[:description],
        address: attributes[:address],
        phones: attributes[:phones],
        smtp_connection_id: @smtp.id
      )
    end
  end
end
