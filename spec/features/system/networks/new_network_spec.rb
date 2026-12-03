# frozen_string_literal: true

RSpec.describe 'Create new Network', type: :feature, js: true do
  subject do
    form_page.form.submit
  end

  include_context :login_as_admin
  let(:form_page) { ActiveAdminPages::NetworksFormPage.new }
  let!(:network_type) { FactoryBot.create(:network_type) }

  before do
    visit new_system_network_path

    form_page.form.field(:name).fill('test')
    form_page.form.field(:type_id).fill(network_type.display_name)
  end

  it 'creates record' do
    subject
    record = System::Network.last
    expect(record).to be_present
    expect(record).to have_attributes(
      name: 'test',
      type_id: network_type.id
    )
  end

  include_examples :changes_records_qty_of, System::Network, by: 1
  include_examples :shows_flash_message, :notice, 'Network was successfully created.'
end
