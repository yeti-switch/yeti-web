# frozen_string_literal: true

RSpec.describe 'Index Routing Groups', type: :feature do
  include_context :login_as_admin

  it 'n+1 checks' do
    routing_groups = create_list(:routing_group, 2, :with_dialpeers)
    visit routing_routing_groups_path
    index_page = ActiveAdminPages::RoutingGroupsIndexPage.new
    routing_groups.each do |routing_group|
      expect(index_page.table.row(routing_group.id)).to have_cell(:id, exact_text: routing_group.id.to_s)
    end
  end
end
