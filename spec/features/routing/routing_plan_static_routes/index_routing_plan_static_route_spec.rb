# frozen_string_literal: true

RSpec.describe 'Index Routing Plan Static Route', :js do
  include_context :login_as_admin

  it 'n+1 checks' do
    static_routes = create_list :static_route, 2, :filled
    visit static_routes_path
    index_page = ActiveAdminPages::RoutingPlanStaticRoutesIndexPage.new
    static_routes.each do |static_route|
      expect(index_page.table.row(static_route.id)).to have_cell(:id, exact_text: static_route.id.to_s)
    end
  end
end
