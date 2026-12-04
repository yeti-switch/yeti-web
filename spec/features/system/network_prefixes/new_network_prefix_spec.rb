# frozen_string_literal: true

RSpec.describe 'Create new Network Prefix', type: :feature, js: true do
  subject do
    form_page.form.submit
  end

  include_context :login_as_admin
  let(:form_page) { ActiveAdminPages::NetworkPrefixesFormPage.new }

  let!(:network) { System::Network.take! }
  before do
    visit new_system_network_prefix_path

    form_page.form.field(:prefix).fill('123')
    fill_in_tom_select 'Network', with: network.name, search: true
  end

  it 'creates record' do
    subject
    record = System::NetworkPrefix.last
    expect(record).to be_present
    expect(record).to have_attributes(
      prefix: '123',
      network_id: network.id,
      number_min_length: 0,
      number_max_length: 100
    )
  end

  include_examples :changes_records_qty_of, System::NetworkPrefix, by: 1
  include_examples :shows_flash_message, :notice, 'Network prefix was successfully created.'

  context 'with changed number_min_length and number_max_length' do
    before do
      form_page.form.field(:number_min_length).fill('5')
      form_page.form.field(:number_max_length).fill('49')
    end

    it 'creates record' do
      subject
      record = System::NetworkPrefix.last
      expect(record).to be_present
      expect(record).to have_attributes(
        prefix: '123',
        network_id: network.id,
        number_min_length: 5,
        number_max_length: 49
      )
    end

    include_examples :changes_records_qty_of, System::NetworkPrefix, by: 1
    include_examples :shows_flash_message, :notice, 'Network prefix was successfully created.'
  end
end
