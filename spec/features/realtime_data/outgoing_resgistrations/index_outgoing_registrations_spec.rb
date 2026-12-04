# frozen_string_literal: true

RSpec.describe 'Index Outgoing Registrations', type: :feature do
  include_context :login_as_admin
  include_context :stub_parallel_map

  let(:index_page) { ActiveAdminPages::OutgoingRegistrationsIndexPage.new }
  let!(:node) { FactoryBot.create(:node) }
  let!(:pop) { FactoryBot.create(:pop) }
  let(:record_attributes) do
    FactoryBot.attributes_for(:outgoing_registration, :filled, pop_id: pop.id, node_id: node.id)
  end
  before do
    stub_jrpc_request(node.rpc_endpoint, 'yeti.show.registrations', [])
      .and_return([record_attributes.stringify_keys])
    visit outgoing_registrations_path(q: { node_id_eq: node.id })
  end

  it 'has record' do
    expect(index_page.table).to have_row_with(:id, record_attributes[:id].to_s)
    row = index_page.table.row_with(:id, record_attributes[:id].to_s)
    expect(row.cell(:pop)).to have_link(pop.name)
    expect(row.cell(:node)).to have_link(node.name)
    expect(row).to have_cell(:last_reply_contacts, text: record_attributes[:last_reply_contacts])
    expect(row).to have_cell(:last_request_contact, text: record_attributes[:last_request_contact])
    expect(index_page.flashes).to have_no_flash(:warning)
    expect(index_page.flashes).to have_no_flash(:error)
  end

  context 'when registration has no attributes' do
    let(:record_attributes) { { id: 123 } }

    it 'has record' do
      expect(index_page.table).to have_row_with(:id, record_attributes[:id].to_s)
      row = index_page.table.row_with(:id, record_attributes[:id].to_s)
      expect(row).to have_cell(:pop, exact_text: '')
      expect(row).to have_cell(:node, exact_text: '')
      expect(row).to have_cell(:last_reply_contacts, exact_text: '')
      expect(row).to have_cell(:last_request_contact, exact_text: '')
      expect(index_page.flashes).to have_no_flash(:warning)
      expect(index_page.flashes).to have_no_flash(:error)
    end
  end
end
