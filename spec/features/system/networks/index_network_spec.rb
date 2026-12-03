# frozen_string_literal: true

RSpec.describe 'Index System Networks', type: :feature do
  include_context :login_as_admin
  let(:index_page) { ActiveAdminPages::NetworksIndexPage.new }

  it 'n+1 checks' do
    system_networks = create_list(:network, 2, :filled, :uniq_name)
    visit system_networks_path
    system_networks.each do |system_network|
      expect(index_page.table.row(system_network.id)).to have_cell(:id, exact_text: system_network.id.to_s)
    end
  end
end
