# frozen_string_literal: true

RSpec.describe 'Index Incoming Registrations', type: :feature do
  include_context :login_as_admin
  include_context :stub_parallel_map

  let(:index_page) { ActiveAdminPages::IncomingRegistrationsIndexPage.new }
  let!(:node) { FactoryBot.create(:node) }
  let(:record_attributes) { FactoryBot.attributes_for(:incoming_registration, :filled) }
  before do
    stub_jrpc_request(node.rpc_endpoint, 'registrar.show.aors', [])
      .and_return([record_attributes.stringify_keys])
    visit incoming_registrations_path
  end

  it 'has record' do
    expect(index_page.table).to have_row_with(:path, /#{Regexp.escape(record_attributes[:path])}/)
    expect(index_page.flashes).to have_no_flash(:warning)
    expect(index_page.flashes).to have_no_flash(:error)
  end
end
