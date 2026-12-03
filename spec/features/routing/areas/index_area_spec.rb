# frozen_string_literal: true

RSpec.describe 'Index Routing Area', type: :feature do
  include_context :login_as_admin

  let(:index_page) { ActiveAdminPages::AreasIndexPage.new }

  it 'n+1 checks' do
    routing_areas = create_list(:area, 2, :filled)
    visit routing_areas_path
    routing_areas.each do |routing_area|
      expect(index_page.table.row(routing_area.id)).to have_cell(:id, exact_text: routing_area.id.to_s)
    end
  end
end
