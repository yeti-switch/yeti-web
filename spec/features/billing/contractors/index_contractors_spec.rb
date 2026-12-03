# frozen_string_literal: true

RSpec.describe 'Index Contractors', type: :feature do
  include_context :login_as_admin

  it 'n+1 checks' do
    vendors = create_list(:vendor, 2)
    visit contractors_path
    index_page = ActiveAdminPages::ContractorsIndexPage.new
    vendors.each do |vendor|
      expect(index_page.table.row(vendor.id)).to have_cell(:id, exact_text: vendor.id.to_s)
    end
  end
end
