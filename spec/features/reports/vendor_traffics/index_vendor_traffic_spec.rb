# frozen_string_literal: true

RSpec.describe 'Index Reports Vendor Traffics', type: :feature do
  include_context :login_as_admin

  let(:index_page) { ActiveAdminPages::VendorTrafficsIndexPage.new }

  it 'n+1 checks' do
    vendor_traffics = create_list(:vendor_traffic, 2)
    visit vendor_traffics_path
    vendor_traffics.each do |vendor_traffic|
      expect(index_page.table.row(vendor_traffic.id)).to have_cell(:id, exact_text: vendor_traffic.id.to_s)
    end
  end
end
