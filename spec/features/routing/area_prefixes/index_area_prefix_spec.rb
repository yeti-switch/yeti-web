# frozen_string_literal: true

RSpec.describe 'Index Routing area prefix', type: :feature do
  include_context :login_as_admin

  let(:index_page) { ActiveAdminPages::AreaPrefixesIndexPage.new }

  it 'n+1 checks' do
    routing_area_prefixes = create_list(:area_prefix, 2)
    visit routing_area_prefixes_path
    routing_area_prefixes.each do |routing_area_prefix|
      expect(index_page.table.row(routing_area_prefix.id)).to have_cell(:id, exact_text: routing_area_prefix.id.to_s)
    end
  end
end
