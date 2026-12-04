# frozen_string_literal: true

RSpec.describe 'Index System Network Prefixes', type: :feature do
  include_context :login_as_admin
  let(:index_page) { ActiveAdminPages::NetworkPrefixesIndexPage.new }

  it 'n+1 checks' do
    system_network_prefixes = create_list(:network_prefix, 2)
    visit system_network_prefixes_path
    system_network_prefixes.each do |system_network_prefix|
      expect(index_page.table.row(system_network_prefix.id)).to have_cell(:id, exact_text: system_network_prefix.id.to_s)
    end
  end
end
