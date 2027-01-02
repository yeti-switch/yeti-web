# frozen_string_literal: true

RSpec.describe 'Index Incoming Registrations', type: :feature do
  include_context :login_as_admin
  include_context :stub_parallel_map

  let(:index_page) { ActiveAdminPages::IncomingRegistrationsIndexPage.new }
  let!(:node) { FactoryBot.create(:node) }
  let!(:gateways) { FactoryBot.create_list(:gateway, 2) }
  let(:rpc_params) { [] }
  let(:query) { nil }
  let(:record_attributes) { FactoryBot.attributes_for(:incoming_registration, :filled) }
  before do
    stub_jrpc_request(node.rpc_endpoint, 'registrar.show.aors', rpc_params)
      .and_return([record_attributes.stringify_keys])
    visit incoming_registrations_path(q: query)
  end

  it 'has record' do
    expect(index_page.table).to have_row_with(:path, /#{Regexp.escape(record_attributes[:path])}/)
    expect(index_page.flashes).to have_no_flash(:warning)
    expect(index_page.flashes).to have_no_flash(:error)
  end

  it 'does not load gateways into the filter' do
    expect(page).to have_select('Gateway', options: ['Any'])
  end

  context 'with filter by gateway' do
    let(:rpc_params) { [gateways.first.id.to_s] }
    let(:query) { { auth_id_eq: gateways.first.id } }

    it 'requests registrations of the gateway and keeps it selected' do
      expect(index_page.table).to have_rows(count: 1)
      expect(index_page.flashes).to have_no_flash(:error)
      expect(page).to have_select('Gateway', options: ['Any', gateways.first.display_name], selected: gateways.first.display_name)
    end
  end
end
