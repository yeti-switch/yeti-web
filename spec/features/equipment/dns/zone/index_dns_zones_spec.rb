# frozen_string_literal: true

RSpec.describe 'Index DNS Zones', type: :feature do
  include_context :login_as_admin
  let(:index_page) { ActiveAdminPages::DnsZonesIndexPage.new }

  it 'n+1 checks' do
    zones = create_list(:dns_zone, 2)
    visit equipment_dns_zones_path
    zones.each do |d|
      expect(index_page.table.row(d.id)).to have_cell(:id, exact_text: d.id.to_s)
    end
  end
end
